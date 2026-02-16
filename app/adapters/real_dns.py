"""RealDNS - 真實 Cloudflare DNS 服務實作。"""

import os

import cloudflare

from app.ports.dns_port import DNSPort


class RealDNS(DNSPort):
    """真實 Cloudflare DNS adapter，透過 Cloudflare API 操作 DNS 記錄。"""

    def __init__(self):
        self._zone_id = os.environ.get("CLOUDFLARE_ZONE_ID", "")
        self._tunnel_id = os.environ.get("CLOUDFLARE_TUNNEL_ID", "")
        self._base_domain = os.environ.get("BASE_DOMAIN", "")
        # 支援兩種認證方式：API Token 或 Global API Key + Email
        api_token = os.environ.get("CLOUDFLARE_API_TOKEN", "")
        api_key = os.environ.get("CLOUDFLARE_API_KEY", "")
        api_email = os.environ.get("CLOUDFLARE_API_EMAIL", "")
        if api_token:
            self._client = cloudflare.Cloudflare(api_token=api_token)
        else:
            self._client = cloudflare.Cloudflare(api_key=api_key, api_email=api_email)
        self._auth_override: bool | None = None
        self._tunnel_override: bool | None = None
        self._created_record_ids: list[str] = []
        self._existing_records: set[str] = set()

    def create_record(self, subdomain: str) -> str:
        """透過 Cloudflare API 建立 CNAME DNS 記錄，指向 Cloudflare Tunnel。"""
        tunnel_target = f"{self._tunnel_id}.cfargotunnel.com"
        record = self._client.dns.records.create(
            zone_id=self._zone_id,
            type="CNAME",
            name=subdomain,
            content=tunnel_target,
            proxied=True,
        )
        record_id = record.id
        self._created_record_ids.append(record_id)
        return record_id

    def record_exists(self, subdomain: str) -> bool:
        """檢查 DNS 記錄是否存在（先查本地 override，再查 Cloudflare API）。"""
        if subdomain in self._existing_records:
            return True
        full_name = f"{subdomain}.{self._base_domain}"
        records = self._client.dns.records.list(
            zone_id=self._zone_id,
            name=full_name,
        )
        return len(list(records)) > 0

    def is_authenticated(self) -> bool:
        """檢查 Cloudflare API 認證是否有效。尊重 _auth_override。"""
        if self._auth_override is not None:
            return self._auth_override
        try:
            self._client.zones.get(zone_id=self._zone_id)
            return True
        except Exception:
            return False

    def is_tunnel_available(self) -> bool:
        """檢查 Cloudflare Tunnel 是否可用。尊重 _tunnel_override。"""
        if self._tunnel_override is not None:
            return self._tunnel_override
        return bool(self._tunnel_id)

    # === 測試用方法 ===

    def set_auth_status(self, authenticated: bool) -> None:
        """設定 Cloudflare API 認證狀態覆寫（Given 步驟使用）。"""
        self._auth_override = authenticated

    def set_tunnel_available(self, available: bool) -> None:
        """設定 Cloudflare Tunnel 可用狀態覆寫（Given 步驟使用）。"""
        self._tunnel_override = available

    def add_existing_record(self, subdomain: str) -> None:
        """預設已存在的 DNS 記錄（Given 步驟使用）。"""
        self._existing_records.add(subdomain)

    def cleanup(self) -> None:
        """刪除場景中建立的 DNS 記錄，重設 override 旗標。"""
        for record_id in self._created_record_ids:
            try:
                self._client.dns.records.delete(
                    dns_record_id=record_id,
                    zone_id=self._zone_id,
                )
            except Exception:
                pass
        self._created_record_ids.clear()
        self._existing_records.clear()
        self._auth_override = None
        self._tunnel_override = None
