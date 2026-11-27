import os

# Tests never send telemetry, even where your shell has a connection string.
os.environ.pop("APPLICATIONINSIGHTS_CONNECTION_STRING", None)
