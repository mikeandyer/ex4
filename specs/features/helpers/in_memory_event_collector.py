"""InMemoryEventCollector - 測試用事件收集器。"""

from app.ports.event_collector import DomainEvent, EventCollector


class InMemoryEventCollector(EventCollector):
    """記憶體內事件收集器（測試用）。"""

    def __init__(self):
        self._events: list[DomainEvent] = []

    def emit(self, event: DomainEvent) -> None:
        self._events.append(event)

    def get_events(self) -> list[DomainEvent]:
        return self._events

    def clear(self) -> None:
        self._events.clear()
