"""FakeNginx - 測試用共享 Nginx 反向代理服務。"""


class FakeNginx:
    """共享 Nginx 反向代理 Fake 實作（測試用）。"""

    def __init__(self):
        self._routes = {}
        self._available = True

    def is_available(self) -> bool:
        """檢查 Fake Nginx 是否可連線。"""
        return self._available

    def route_exists(self, subdomain: str) -> bool:
        """檢查指定 subdomain 的路由是否已存在。"""
        return subdomain in self._routes

    def create_route(self, subdomain: str, container_port: int, base_domain: str) -> str:
        """建立 Fake Nginx server block，回傳 proxy_config_path。"""
        proxy_config_path = f"/etc/nginx/conf.d/{subdomain}.conf"
        self._routes[subdomain] = {
            "subdomain": subdomain,
            "container_port": container_port,
            "base_domain": base_domain,
            "proxy_config_path": proxy_config_path,
        }
        return proxy_config_path

    # === 測試用方法 ===

    def set_available(self, available: bool) -> None:
        """設定 Nginx 可用狀態（Given 步驟使用）。"""
        self._available = available

    def add_existing_route(self, subdomain: str) -> None:
        """預設已存在的路由（Given 步驟使用）。"""
        self._routes[subdomain] = {"subdomain": subdomain, "existing": True}
