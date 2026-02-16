"""FakeDNS - 測試用 DNS 服務。"""


class FakeDNS:
    """DNS Fake 實作（測試用）。"""

    def __init__(self):
        self._records = {}

    def create_record(self, subdomain: str) -> dict:
        result = {
            "subdomain": subdomain,
            "url": f"https://{subdomain}.example.com",
            "created": True,
        }
        self._records[subdomain] = result
        return result

    def record_exists(self, subdomain: str) -> bool:
        return subdomain in self._records

    # === 測試用方法 ===

    def add_existing_record(self, subdomain: str) -> None:
        """預設已存在的 DNS 記錄（Given 步驟使用）。"""
        self._records[subdomain] = {"subdomain": subdomain, "existing": True}
