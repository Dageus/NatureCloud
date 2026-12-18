package io.github.dageus.naturecloud.webserver.cost;

final class Snapshot {
  private final long cpuNanos;
  private final long allocatedBytes;

  Snapshot(long cpuNanos, long allocatedBytes) {
    this.cpuNanos = cpuNanos;
    this.allocatedBytes = allocatedBytes;
  }

  long cpuNanos() {
    return cpuNanos;
  }

  long allocatedBytes() {
    return allocatedBytes;
  }
}
