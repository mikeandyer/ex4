"""InfrastructurePort - 基礎設施服務介面。"""

from abc import ABC, abstractmethod


class InfrastructurePort(ABC):
    """基礎設施服務介面。"""

    @abstractmethod
    def provision(
        self,
        subdomain: str,
        cpu: int,
        memory: str,
        storage: str,
        infra_type: str,
    ) -> dict:
        """配置基礎設施資源。"""
        pass
