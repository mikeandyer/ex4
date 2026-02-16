"""EventCollector Port Interface。"""

from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from datetime import datetime
from typing import Any


@dataclass
class DomainEvent:
    """領域事件基類。"""

    event_type: str
    data: dict = field(default_factory=dict)
    timestamp: datetime = field(default_factory=datetime.utcnow)


class EventCollector(ABC):
    """事件收集器介面。"""

    @abstractmethod
    def emit(self, event: DomainEvent) -> None:
        """發送領域事件。"""
        pass

    @abstractmethod
    def get_events(self) -> list[DomainEvent]:
        """取得所有已收集的事件。"""
        pass

    @abstractmethod
    def clear(self) -> None:
        """清空所有事件。"""
        pass
