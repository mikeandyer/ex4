"""AdapterStrategy - 外部服務 Adapter 策略介面。

Strategy Pattern：定義 Fake ↔ Real Adapter 切換的統一介面。
environment.py 透過此介面操作，不關心底層是 Fake 還是 Real。
"""

from abc import ABC, abstractmethod
from types import SimpleNamespace


class AdapterStrategy(ABC):
    """外部服務 Adapter 策略介面。"""

    @abstractmethod
    def setup(self) -> None:
        """Session 層級的初始化（如啟動 Testcontainers）。在 before_all 呼叫。"""
        pass

    @abstractmethod
    def create_externals(self) -> SimpleNamespace:
        """建立一組外部服務實例。在 before_scenario 呼叫。"""
        pass

    @abstractmethod
    def cleanup_scenario(self, externals: SimpleNamespace) -> None:
        """清理場景中建立的資源。在 after_scenario 呼叫。"""
        pass

    @abstractmethod
    def teardown(self) -> None:
        """Session 層級的清理（如關閉 Testcontainers）。在 after_all 呼叫。"""
        pass
