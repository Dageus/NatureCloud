package io.github.dageus.naturecloud.instrumentation;

public class RequestComplexity {
  long instructions;
  long allocations;

  public long getInstructions() {
    return instructions;
  }

  public long getAllocations() {
    return allocations;
  }
}
