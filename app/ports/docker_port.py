"""DockerPort - Docker Engine 服務介面。"""

from abc import ABC, abstractmethod


class DockerPort(ABC):
    """Docker Engine 服務介面。"""

    @abstractmethod
    def run_wordpress_container(
        self,
        db_host: str,
        db_name: str,
        db_user: str,
        db_password: str,
    ) -> dict:
        """啟動 WordPress Docker 容器，回傳 container_id 和 container_port。"""
        pass

    @abstractmethod
    def is_available(self) -> bool:
        """檢查 Docker Engine 是否處於運行中狀態。"""
        pass

    @abstractmethod
    def is_container_running(self, container_id: str) -> bool:
        """檢查指定容器是否正在運行。"""
        pass

    @abstractmethod
    def check_http(self, port: int) -> bool:
        """透過 port 檢查 HTTP 是否可存取。"""
        pass
