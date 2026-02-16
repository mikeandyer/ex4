"""FakeDNS - 測試用 DNS 服務。"""

import uuid


class FakeDNS:
    """DNS Fake 實作（測試用）。"""

    def __init__(self):
        self._records = {}
        self._authenticated = True
        self._tunnel_available = True

    def create_record(self, subdomain: str) -> str:
        """建立 DNS 記錄，回傳 dns_record_id。"""
        dns_record_id = f"dns-rec-{uuid.uuid4().hex[:8]}"
        self._records[subdomain] = {
            "subdomain": subdomain,
            "dns_record_id": dns_record_id,
        }
        return dns_record_id

    def record_exists(self, subdomain: str) -> bool:
        return subdomain in self._records

    def is_authenticated(self) -> bool:
        return self._authenticated

    def is_tunnel_available(self) -> bool:
        return self._tunnel_available

    # === 測試用方法 ===

    def add_existing_record(self, subdomain: str) -> None:
        """預設已存在的 DNS 記錄（Given 步驟使用）。"""
        self._records[subdomain] = {"subdomain": subdomain, "existing": True}

    def set_auth_status(self, authenticated: bool) -> None:
        """設定 Cloudflare API 認證狀態（Given 步驟使用）。"""
        self._authenticated = authenticated

    def set_tunnel_available(self, available: bool) -> None:
        """設定 Cloudflare Tunnel 可用狀態（Given 步驟使用）。"""
        self._tunnel_available = available
