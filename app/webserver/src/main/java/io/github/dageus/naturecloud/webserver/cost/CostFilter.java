package io.github.dageus.naturecloud.webserver.cost;

import java.io.IOException;

import com.sun.net.httpserver.Filter;
import com.sun.net.httpserver.HttpExchange;

public class CostFilter extends Filter {
  private final CostMeter meter = new CostMeter();

  @Override
  public void doFilter(HttpExchange exchange, Filter.Chain chain) throws IOException {
    if ("OPTIONS".equalsIgnoreCase(exchange.getRequestMethod())) {
      chain.doFilter(exchange);
      return;
    }

    chain.doFilter(new CostExchange(exchange, meter.start(), meter));
  }

  @Override
  public String description() {
    return "Adds X-Cost-* headers";
  }
}
