"""FakeHttpHealthCheck - 測試用 HTTP 健康檢查服務。"""


class FakeHttpHealthCheck:
    """HTTP 健康檢查 Fake 實作（測試用）。"""

    def __init__(self):
        self._status_overrides = {}
        self._wp_marker_overrides = {}

    def check_status(self, url: str) -> int:
        """回傳指定 URL 的 HTTP 狀態碼（預設 200）。"""
        return self._status_overrides.get(url, 200)

    def contains_wp_marker(self, url: str) -> bool:
        """檢查指定 URL 的回應是否包含 WordPress 特徵標記（預設 True）。"""
        return self._wp_marker_overrides.get(url, True)

    # === 測試用方法 ===

    def set_status_for_url(self, url: str, status_code: int) -> None:
        """設定特定 URL 的 HTTP 回應狀態碼（Given 步驟使用）。"""
        self._status_overrides[url] = status_code

    def set_wp_marker_for_url(self, url: str, contains: bool) -> None:
        """設定特定 URL 是否包含 WordPress 特徵標記（Given 步驟使用）。"""
        self._wp_marker_overrides[url] = contains
