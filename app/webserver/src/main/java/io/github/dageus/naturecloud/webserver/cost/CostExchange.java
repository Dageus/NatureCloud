package io.github.dageus.naturecloud.webserver.cost;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.URI;

import com.sun.net.httpserver.Headers;
import com.sun.net.httpserver.HttpContext;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpPrincipal;

import io.github.dageus.naturecloud.instrumentation.InstructionCounter;
import io.github.dageus.naturecloud.instrumentation.RequestComplexity;

class CostExchange extends HttpExchange {

  private final HttpExchange inner;

  CostExchange(HttpExchange inner) {
    this.inner = inner;
  }

  @Override
  public void sendResponseHeaders(int rCode, long length) throws IOException {
    if (rCode == 200) {
      RequestComplexity requestComplexity = InstructionCounter.pop();
      Headers headers = inner.getResponseHeaders();
      headers.add("X-Cost-Instructions", Long.toString(requestComplexity.getInstructions()));
      headers.add("X-Cost-Allocations", Long.toString(requestComplexity.getAllocations()));
    }
    inner.sendResponseHeaders(rCode, length);
  }

  @Override
  public Object getAttribute(String name) {
    return inner.getAttribute(name);
  }

  @Override
  public Headers getRequestHeaders() {
    return inner.getRequestHeaders();
  }

  @Override
  public Headers getResponseHeaders() {
    return inner.getResponseHeaders();
  }

  @Override
  public URI getRequestURI() {
    return inner.getRequestURI();
  }

  @Override
  public String getRequestMethod() {
    return inner.getRequestMethod();
  }

  @Override
  public HttpContext getHttpContext() {
    return inner.getHttpContext();
  }

  @Override
  public InputStream getRequestBody() {
    return inner.getRequestBody();
  }

  @Override
  public OutputStream getResponseBody() {
    return inner.getResponseBody();
  }

  @Override
  public InetSocketAddress getRemoteAddress() {
    return inner.getRemoteAddress();
  }

  @Override
  public int getResponseCode() {
    return inner.getResponseCode();
  }

  @Override
  public InetSocketAddress getLocalAddress() {
    return inner.getLocalAddress();
  }

  @Override
  public String getProtocol() {
    return inner.getProtocol();
  }

  @Override
  public void setAttribute(String name, Object value) {
    inner.setAttribute(name, value);
  }

  @Override
  public void setStreams(InputStream i, OutputStream o) {
    inner.setStreams(i, o);
  }

  @Override
  public HttpPrincipal getPrincipal() {
    return inner.getPrincipal();
  }

  @Override
  public void close() {
    inner.close();
  }

}
