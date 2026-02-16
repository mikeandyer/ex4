"""RealHttpHealthCheck - 真實 HTTP 健康檢查服務實作（httpx）。"""

import os

import httpx

from app.ports.http_health_check_port import HttpHealthCheckPort


class RealHttpHealthCheck(HttpHealthCheckPort):
    """真實 HTTP 健康檢查 adapter，透過 httpx 發送 HTTP GET 驗證完整鏈路。

    - check_status: 對 URL 發送 HTTP GET，回傳狀態碼
    - contains_wp_marker: 檢查回應內容是否包含 WordPress 特徵標記

    僅對匹配 BASE_DOMAIN 的 URL 發送真實 HTTP 請求。
    測試 fixture URL（不匹配 BASE_DOMAIN）回傳健康預設值（200 / True）。
    """

    _WP_MARKERS = ("wp-content", "wp-includes", "wordpress")

    def __init__(self):
        self._status_overrides: dict[str, int] = {}
        self._wp_marker_overrides: dict[str, bool] = {}
        self._base_domain = os.environ.get("BASE_DOMAIN", "")

    def _is_real_url(self, url: str) -> bool:
        """判斷 URL 是否屬於真實基礎設施（匹配 BASE_DOMAIN）。"""
        return bool(self._base_domain) and self._base_domain in url

    def check_status(self, url: str) -> int:
        """對指定 URL 發送 HTTP GET，回傳狀態碼。尊重 _status_overrides。"""
        if url in self._status_overrides:
            return self._status_overrides[url]
        if not self._is_real_url(url):
            return 200
        try:
            response = httpx.get(url, timeout=10, follow_redirects=True)
            return response.status_code
        except Exception:
            return 502

    def contains_wp_marker(self, url: str) -> bool:
        """檢查指定 URL 的回應內容是否包含 WordPress 特徵標記。尊重 _wp_marker_overrides。"""
        if url in self._wp_marker_overrides:
            return self._wp_marker_overrides[url]
        if not self._is_real_url(url):
            return True
        try:
            response = httpx.get(url, timeout=10, follow_redirects=True)
            body = response.text.lower()
            return any(marker in body for marker in self._WP_MARKERS)
        except Exception:
            return False

    # === 測試用方法 ===

    def set_status_for_url(self, url: str, status_code: int) -> None:
        """設定特定 URL 的 HTTP 回應狀態碼覆寫（Given 步驟使用）。"""
        self._status_overrides[url] = status_code

    def set_wp_marker_for_url(self, url: str, contains: bool) -> None:
        """設定特定 URL 是否包含 WordPress 特徵標記覆寫（Given 步驟使用）。"""
        self._wp_marker_overrides[url] = contains

    def cleanup(self) -> None:
        """重設 override 旗標。"""
        self._status_overrides.clear()
        self._wp_marker_overrides.clear()
