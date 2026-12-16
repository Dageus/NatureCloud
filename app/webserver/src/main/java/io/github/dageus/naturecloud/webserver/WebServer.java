package io.github.dageus.naturecloud.webserver;

import java.net.InetSocketAddress;

import com.sun.net.httpserver.HttpServer;

import io.github.dageus.naturecloud.dna.DnaHandler;
import io.github.dageus.naturecloud.fractals.FractalsHandler;
import io.github.dageus.naturecloud.grayscott.GrayScottHandler;

public class WebServer {
    public static void main(String[] args) throws Exception {
        HttpServer server = HttpServer.create(new InetSocketAddress(8000), 0);
        server.setExecutor(java.util.concurrent.Executors.newCachedThreadPool());
        server.createContext("/", new RootHandler());
        server.createContext("/fractals", new FractalsHandler());
        server.createContext("/dna", new DnaHandler());
        server.createContext("/grayscott", new GrayScottHandler());
        server.start();
    }
}
