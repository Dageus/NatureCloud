package io.github.dageus.naturecloud.instrumentation;

import java.lang.instrument.Instrumentation;
import java.util.Arrays;
import java.util.List;

public class InstrumentationAgent {
  static final String DEFAULT_PACKAGES = "io.github.dageus.naturecloud.fractals,"
      + "io.github.dageus.naturecloud.dna,"
      + "io.github.dageus.naturecloud.grayscott";

  public static final String INSTRUMENTATION_ENABLED = "naturecloud.instrumentation.enabled";

  /**
   * Invoked by the JVM before the application's main method.
   *
   * <p>
   * Usage: {@code -javaagent:instrumentation.jar[=packages[:dumpDir]]}
   * - packages: comma-separated package prefixes to instrument
   * (default: the fractals, dna and grayscott workload packages.
   * The webserver and its X-Cost-* measurement code are not instrumented)
   * - dumpDir: if set, instrumented .class files are also written there (debug
   * only)
   *
   * @param agentArgs the text after '=' in -javaagent, or null if there is none
   * @param inst      handle used to register the transformer
   */
  public static void premain(String agentArgs, Instrumentation inst) {
    String packages = DEFAULT_PACKAGES;
    String dumpDir = null;

    if (agentArgs != null && !agentArgs.isBlank()) {
      String[] parts = agentArgs.split(":", 2);
      if (!parts[0].isBlank())
        packages = parts[0];
      if (parts.length == 2 && !parts[1].isBlank())
        dumpDir = parts[1];
    }

    List<String> packageList = Arrays.asList(packages.split(","));
    inst.addTransformer(new CountingTransformer(packageList, dumpDir), false);
    System.setProperty(INSTRUMENTATION_ENABLED, "true");
  }
}
