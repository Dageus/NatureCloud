package io.github.dageus.naturecloud.instrumentation;

import java.io.ByteArrayInputStream;
import java.lang.instrument.ClassFileTransformer;
import java.lang.instrument.IllegalClassFormatException;
import java.security.ProtectionDomain;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

import javassist.ClassPool;
import javassist.CtBehavior;
import javassist.CtClass;
import javassist.bytecode.AccessFlag;
import javassist.bytecode.BadBytecode;
import javassist.bytecode.Bytecode;
import javassist.bytecode.CodeAttribute;
import javassist.bytecode.CodeIterator;
import javassist.bytecode.ConstPool;
import javassist.bytecode.MethodInfo;
import javassist.bytecode.Opcode;
import javassist.bytecode.analysis.ControlFlow;
import javassist.bytecode.analysis.ControlFlow.Block;

public class CountingTransformer implements ClassFileTransformer {
  static class BasicBlock {

    /**
     * Bytecode index corresponding to the start of the basic block.
     */
    final int position;

    /**
     * Length of the basic block.
     */
    final int length;

    /**
     * Number of instructions.
     */
    int instructions;

    /**
     * Number of allocations (subset of instructions).
     */
    int allocations;

    BasicBlock(int position, int length) {
      this.length = length;
      this.position = position;
    }
  }

  private final List<String> packageNameList;

  private final String writeDestination;

  private final ClassPool pool = ClassPool.getDefault();

  public CountingTransformer(List<String> packageNameList, String writeDestination) {
    this.packageNameList = packageNameList;
    this.writeDestination = writeDestination;
  }

  private static boolean isAllocation(int op) {
    switch (op) {
      case Opcode.NEW:
      case Opcode.NEWARRAY:
      case Opcode.ANEWARRAY:
      case Opcode.MULTIANEWARRAY:
        return true;
      default:
        return false;
    }
  }

  private static List<BasicBlock> getBasicBlocks(CtBehavior behavior) throws BadBytecode {
    List<BasicBlock> bbs = new ArrayList<>();

    for (Block block : new ControlFlow(behavior.getDeclaringClass(), behavior.getMethodInfo()).basicBlocks()) {
      bbs.add(
          new BasicBlock(block.position(), block.length()));
    }

    return bbs;
  }

  protected void transform(CtBehavior behavior) throws Exception {
    MethodInfo mi = behavior.getMethodInfo();

    CodeAttribute codeAttribute = mi.getCodeAttribute();
    if (codeAttribute == null) {
      return;
    }

    ConstPool constPool = mi.getConstPool();

    List<BasicBlock> blocks = getBasicBlocks(behavior);

    CodeIterator it = codeAttribute.iterator();
    for (BasicBlock block : blocks) {
      it.move(block.position);
      while (it.hasNext() && it.lookAhead() < block.position + block.length) {
        int pos = it.next();
        int op = it.byteAt(pos);

        block.instructions++;

        if (isAllocation(op)) {
          block.allocations++;
        }
      }
    }

    blocks.sort(Comparator.comparingInt(b -> b.position));

    for (int i = blocks.size() - 1; i >= 0; i--) {
      BasicBlock block = blocks.get(i);
      Bytecode b = new Bytecode(constPool);
      b.addIconst(block.instructions);
      b.addIconst(block.allocations);
      b.addInvokestatic(InstructionCounter.class.getName(), "add", "(II)V");
      it.insertAt(block.position, b.get());
    }

    codeAttribute.computeMaxStack();
    mi.rebuildStackMapIf6(pool, behavior.getDeclaringClass().getClassFile());
  }

  protected void transform(CtClass clazz) throws Exception {
    for (CtBehavior behavior : clazz.getDeclaredBehaviors()) {
      if ((AccessFlag.ABSTRACT & behavior.getModifiers()) == 0) {
        transform(behavior);
      }
    }
  }

  public final byte[] transform(byte[] classfileBuffer) {
    byte[] bytecode = null;
    CtClass cc = null;

    try {
      cc = pool.makeClass(new ByteArrayInputStream(classfileBuffer));
      transform(cc);
      if (writeDestination != null) {
        cc.writeFile(writeDestination);
      }
      bytecode = cc.toBytecode();
    } catch (Exception e) {
      e.printStackTrace();
    } finally {
      if (cc != null) {
        try {
          cc.detach();
        } catch (Exception ignored) {
        }
      }
    }

    return bytecode;
  }

  @Override
  public final byte[] transform(ClassLoader loader, String className, Class<?> classBeingRedefined,
      ProtectionDomain protectionDomain, byte[] classfileBuffer) throws IllegalClassFormatException {
    if (className == null) {
      return null;
    }

    String canonicalClassName = className.replace('/', '.');
    if (canonicalClassName.startsWith(InstructionCounter.class.getPackageName())) {
      return null;
    }

    for (String packageName : packageNameList) {
      if (canonicalClassName.startsWith(packageName)) {
        return transform(classfileBuffer);
      }
    }
    return null;
  }
}
