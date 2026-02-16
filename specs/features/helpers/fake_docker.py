"""FakeDocker - 測試用 Docker Engine 服務。"""


class FakeDocker:
    """Docker Engine Fake 實作（測試用）。"""

    def __init__(self):
        self._containers = {}
        self._available = True
        self._next_port = 8081
        self._http_overrides = {}
        self._check_http_global_override = None

    def run_wordpress_container(
        self,
        db_host: str,
        db_name: str,
        db_user: str,
        db_password: str,
    ) -> dict:
        """啟動 Fake WordPress 容器。"""
        container_id = f"ctn-fake-{len(self._containers) + 1}"
        port = self._next_port
        self._next_port += 1
        self._containers[container_id] = {
            "container_id": container_id,
            "port": port,
            "running": True,
        }
        return {"container_id": container_id, "container_port": port}

    def is_available(self) -> bool:
        """檢查 Fake Docker Engine 是否運行中。"""
        return self._available

    def is_container_running(self, container_id: str) -> bool:
        """檢查 Fake 容器是否運行中。"""
        container = self._containers.get(container_id)
        return container is not None and container["running"]

    def check_http(self, port: int) -> bool:
        """Fake HTTP 健康檢查。"""
        if self._check_http_global_override is not None:
            return self._check_http_global_override
        if port in self._http_overrides:
            return self._http_overrides[port]
        for container in self._containers.values():
            if container["port"] == port and container["running"]:
                return True
        return False

    # === 測試用方法 ===

    def set_available(self, available: bool) -> None:
        """設定 Docker Engine 可用狀態（Given 步驟使用）。"""
        self._available = available

    def register_container(
        self, container_id: str, port: int, running: bool = True,
    ) -> None:
        """手動註冊容器（Given 步驟使用，用於設定前置狀態）。"""
        self._containers[container_id] = {
            "container_id": container_id,
            "port": port,
            "running": running,
        }

    def set_check_http_result(self, port: int, result: bool) -> None:
        """覆寫特定 port 的 HTTP 健康檢查結果（Given 步驟使用）。"""
        self._http_overrides[port] = result

    def set_check_http_global_override(self, result: bool) -> None:
        """覆寫所有 port 的 HTTP 健康檢查結果（Given 步驟使用）。"""
        self._check_http_global_override = result
