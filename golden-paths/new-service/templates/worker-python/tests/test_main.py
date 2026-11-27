import threading

import pytest
from opentelemetry import trace
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import SimpleSpanProcessor
from opentelemetry.sdk.trace.export.in_memory_span_exporter import InMemorySpanExporter
from opentelemetry.trace import SpanKind, StatusCode

import main
import telemetry

spans = InMemorySpanExporter()
provider = TracerProvider()
provider.add_span_processor(SimpleSpanProcessor(spans))
trace.set_tracer_provider(provider)


@pytest.fixture(autouse=True)
def clear_spans():
    spans.clear()


def test_each_unit_of_work_is_one_server_span():
    main.tick()
    [span] = spans.get_finished_spans()
    assert span.name == "heartbeat"
    assert span.kind == SpanKind.SERVER
    assert span.status.status_code != StatusCode.ERROR


def test_a_failed_unit_marks_its_span_failed(monkeypatch):
    def fail():
        raise RuntimeError("boom")

    monkeypatch.setattr(main, "do_work", fail)
    with pytest.raises(RuntimeError):
        main.tick()
    [span] = spans.get_finished_spans()
    assert span.status.status_code == StatusCode.ERROR
    assert [e.name for e in span.events] == ["exception"]


def test_run_keeps_going_after_a_failure_and_stops_when_asked(monkeypatch):
    stop = threading.Event()
    calls = []

    def work():
        calls.append(1)
        if len(calls) == 1:
            raise RuntimeError("first one fails")
        stop.set()

    monkeypatch.setattr(main, "do_work", work)
    main.run(stop, interval=0)
    assert len(calls) == 2
    assert len(spans.get_finished_spans()) == 2


def test_telemetry_is_off_without_a_connection_string():
    assert telemetry.configure() is False
    telemetry.shutdown()  # a no-op when telemetry is off
