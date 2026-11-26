# Load Balancer

2 way solution:

- Gateway (Go): fast proxy that intercepts http requests

- Oracle (Python): background process running something like `River`

communication should be done via IPC or gRPC between both services

## MVP

A simple go proxy that uses moving average predictions.

The oracle comes later
