"""NginxPort - 共享 Nginx 反向代理服務介面。"""

from abc import ABC, abstractmethod


class NginxPort(ABC):
    """共享 Nginx 反向代理服務介面。"""

    @abstractmethod
    def is_available(self) -> bool:
        """檢查 Nginx 是否處於運行中且可連線。"""
        pass

    @abstractmethod
    def route_exists(self, subdomain: str) -> bool:
        """檢查指定 subdomain 的 server block 是否已存在。"""
        pass

    @abstractmethod
    def create_route(self, subdomain: str, container_port: int, base_domain: str) -> str:
        """建立 Nginx server block 設定，回傳 proxy_config_path。"""
        pass
