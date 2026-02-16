"""FakeInfrastructure - 測試用基礎設施服務。"""


class FakeInfrastructure:
    """基礎設施 Fake 實作（測試用）。"""

    def __init__(self):
        self._provisioned = {}
        self._statuses = {}

    def provision(
        self,
        subdomain: str,
        cpu: int,
        memory: str,
        storage: str,
        infra_type: str,
    ) -> dict:
        result = {
            "subdomain": subdomain,
            "cpu": cpu,
            "memory": memory,
            "storage": storage,
            "infra_type": infra_type,
        }
        self._provisioned[subdomain] = result
        return result

    # === 測試用方法 ===

    def get_provisioned(self, subdomain: str) -> dict | None:
        """查詢已配置的資源（驗證用）。"""
        return self._provisioned.get(subdomain)

    def set_status(self, website_id: str, status: str) -> None:
        """設定基礎設施狀態（Given 步驟使用）。"""
        self._statuses[website_id] = status

    def get_status(self, website_id: str) -> str:
        """查詢基礎設施狀態。"""
        return self._statuses.get(website_id, "available")
