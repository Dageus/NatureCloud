package io.github.dageus.naturecloud.webserver;

import java.net.InetSocketAddress;
import java.util.concurrent.Executors;

import com.sun.net.httpserver.HttpServer;

import io.github.dageus.naturecloud.dna.DnaHandler;
import io.github.dageus.naturecloud.fractals.FractalsHandler;
import io.github.dageus.naturecloud.grayscott.GrayScottHandler;
import io.github.dageus.naturecloud.webserver.cost.CostFilter;

public class WebServer {
  public static void main(String[] args) throws Exception {
    HttpServer server = HttpServer.create(new InetSocketAddress(8000), 0);
    server.setExecutor(Executors.newCachedThreadPool());

    CostFilter costFilter = new CostFilter();

    // app
    server.createContext("/", new RootHandler());
    server.createContext("/fractals", new FractalsHandler()).getFilters().add(costFilter);
    server.createContext("/dna", new DnaHandler()).getFilters().add(costFilter);
    server.createContext("/grayscott", new GrayScottHandler()).getFilters().add(costFilter);

    server.start();
  }
}
