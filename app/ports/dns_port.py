"""DNSPort - DNS 服務介面。"""

from abc import ABC, abstractmethod


class DNSPort(ABC):

    @abstractmethod
    def create_record(self, subdomain: str) -> str:
        """建立 DNS 記錄，回傳 dns_record_id。"""
        pass

    @abstractmethod
    def record_exists(self, subdomain: str) -> bool:
        """檢查 DNS 記錄是否存在。"""
        pass

    @abstractmethod
    def is_authenticated(self) -> bool:
        """檢查 Cloudflare API 認證是否有效。"""
        pass

    @abstractmethod
    def is_tunnel_available(self) -> bool:
        """檢查 Cloudflare Tunnel 是否處於運行中。"""
        pass
