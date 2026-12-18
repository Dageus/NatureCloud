package io.github.dageus.naturecloud.webserver.cost;

import java.lang.management.ManagementFactory;

import com.sun.management.ThreadMXBean;
import com.sun.net.httpserver.Headers;

import io.github.dageus.naturecloud.instrumentation.InstructionCounter;
import io.github.dageus.naturecloud.instrumentation.InstrumentationAgent;
import io.github.dageus.naturecloud.instrumentation.RequestComplexity;

final class CostMeter {
  private final ThreadMXBean bean;
  private final boolean instrumentationEnabled = Boolean.getBoolean(InstrumentationAgent.INSTRUMENTATION_ENABLED);
  private final boolean threadCpuTimeSupported;
  private final boolean threadAllocatedBytesSupported;

  CostMeter() {
    this.bean = (ThreadMXBean) ManagementFactory.getThreadMXBean();
    this.threadCpuTimeSupported = bean.isThreadCpuTimeSupported();
    if (this.threadCpuTimeSupported && !bean.isThreadCpuTimeEnabled())
      bean.setThreadCpuTimeEnabled(true);

    this.threadAllocatedBytesSupported = bean.isThreadAllocatedMemorySupported();
    if (this.threadAllocatedBytesSupported && !bean.isThreadAllocatedMemoryEnabled())
      bean.setThreadAllocatedMemoryEnabled(true);
  }

  Snapshot start() {
    if (this.instrumentationEnabled)
      InstructionCounter.reset();
    long startAllocatedBytes = bean.getCurrentThreadAllocatedBytes();
    long startCpuNanos = bean.getCurrentThreadCpuTime();
    return new Snapshot(startCpuNanos, startAllocatedBytes);
  }

  void addHeaders(Snapshot start, Headers headers) {
    long currAllocatedBytes = bean.getCurrentThreadAllocatedBytes();
    long currCpuNanos = bean.getCurrentThreadCpuTime();

    if (this.threadAllocatedBytesSupported)
      headers.add("X-Cost-Allocated-Bytes", Long.toString(currAllocatedBytes - start.allocatedBytes()));

    if (this.threadCpuTimeSupported)
      headers.add("X-Cost-Cpu-Nanos", Long.toString(currCpuNanos - start.cpuNanos()));

    if (instrumentationEnabled) {
      RequestComplexity requestComplexity = InstructionCounter.pop();
      headers.add("X-Cost-Instructions", Long.toString(requestComplexity.getInstructions()));
      headers.add("X-Cost-Allocations", Long.toString(requestComplexity.getAllocations()));
    }
  }

}
