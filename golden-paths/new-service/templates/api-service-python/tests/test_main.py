from fastapi.testclient import TestClient

import main
import telemetry


def test_health_answers_200():
    with TestClient(main.app) as client:
        response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_hello():
    with TestClient(main.app) as client:
        response = client.get("/")
    assert response.status_code == 200
    assert response.json() == {"message": "Hello from __APP_NAME__"}


def test_telemetry_is_off_without_a_connection_string():
    assert telemetry.configure() is False
    telemetry.shutdown()  # a no-op when telemetry is off
