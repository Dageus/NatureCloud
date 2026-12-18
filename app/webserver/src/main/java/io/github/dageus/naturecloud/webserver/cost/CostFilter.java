package io.github.dageus.naturecloud.webserver.cost;

import java.io.IOException;

import com.sun.net.httpserver.Filter;
import com.sun.net.httpserver.HttpExchange;

import io.github.dageus.naturecloud.instrumentation.InstructionCounter;
import io.github.dageus.naturecloud.instrumentation.InstrumentationAgent;

public class CostFilter extends Filter {
  private final boolean instrumentationEnabled = Boolean.getBoolean(InstrumentationAgent.INSTRUMENTATION_ENABLED);

  @Override
  public void doFilter(HttpExchange exchange, Filter.Chain chain) throws IOException {
    if (!instrumentationEnabled
        || "OPTIONS".equalsIgnoreCase(exchange.getRequestMethod())) {
      chain.doFilter(exchange);
      return;
    }
    InstructionCounter.reset();
    chain.doFilter(new CostExchange(exchange));
  }

  @Override
  public String description() {
    return "Adds X-Cost-* headers";
  }
}
