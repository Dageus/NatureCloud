## Instrumentation

This package contains the agent that will count the instructions per workload on the Java apps.

### How to build

1. Make sure your `JAVA_HOME` environment variable is set to Java 11+ distribution
2. Run `mvn clean package`

### How to run locally

To run Web Server locally, execute this command:

```
java -cp target/instrumentation-1.0.0-SNAPSHOT-jar-with-dependencies.jar io.github.dageus.naturecloud.instrumentation.InstrumentationAgent
```
