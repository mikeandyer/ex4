"""FakeWordPress - 測試用 WordPress 服務。"""


class FakeWordPress:
    """WordPress Fake 實作（測試用）。"""

    def __init__(self):
        self._installed = {}
        self._configured = {}
        self._statuses = {}
        self._db_statuses = {}

    def install(self, subdomain: str) -> dict:
        result = {
            "subdomain": subdomain,
            "wp_url": f"https://{subdomain}.example.com",
            "wp_admin_url": f"https://{subdomain}.example.com/wp-admin",
            "wp_admin_user": "admin",
            "wp_admin_password": "auto-generated-password",
        }
        self._installed[subdomain] = result
        self._statuses[subdomain] = "running"
        return result

    def configure(self, subdomain: str, site_name: str, industry: str) -> dict:
        result = {
            "subdomain": subdomain,
            "site_name": site_name,
            "industry": industry,
            "configured": True,
        }
        self._configured[subdomain] = result
        return result

    def get_status(self, subdomain: str) -> str:
        return self._statuses.get(subdomain, "running")

    # === 測試用方法 ===

    def set_status(self, subdomain: str, status: str) -> None:
        """設定 WordPress 實例狀態（Given 步驟使用）。"""
        self._statuses[subdomain] = status

    def set_db_status(self, subdomain: str, status: str) -> None:
        """設定資料庫狀態（Given 步驟使用）。"""
        self._db_statuses[subdomain] = status

    def get_db_status(self, subdomain: str) -> str:
        """查詢資料庫狀態。"""
        return self._db_statuses.get(subdomain, "available")
