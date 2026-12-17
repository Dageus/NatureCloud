package io.github.dageus.naturecloud.instrumentation;

public final class InstructionCounter {

  private static final ThreadLocal<RequestComplexity> threadCost = ThreadLocal
      .withInitial(() -> new RequestComplexity());

  private InstructionCounter() {
  }

  public static void add(int instructions, int allocations) {
    RequestComplexity tc = threadCost.get();
    tc.instructions += instructions;
    tc.allocations += allocations;
  }

  public static RequestComplexity read() {
    // FIXME: I think this returns a reference to the real object saved inside
    // `ThreadLocal`.
    //
    // it iz what it iz
    return threadCost.get();
  }

  public static void reset() {
    threadCost.remove();
  }

  public static RequestComplexity pop() {
    RequestComplexity i = threadCost.get();
    threadCost.remove();
    return i;
  }
}
