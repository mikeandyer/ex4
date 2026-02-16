"""HttpHealthCheckPort - HTTP 健康檢查服務介面。"""

from abc import ABC, abstractmethod


class HttpHealthCheckPort(ABC):
    """HTTP 健康檢查服務介面（用於驗證 DNS 存取鏈路）。"""

    @abstractmethod
    def check_status(self, url: str) -> int:
        """對指定 URL 發送 HTTP GET，回傳狀態碼。"""
        pass

    @abstractmethod
    def contains_wp_marker(self, url: str) -> bool:
        """檢查指定 URL 的回應內容是否包含 WordPress 特徵標記。"""
        pass
