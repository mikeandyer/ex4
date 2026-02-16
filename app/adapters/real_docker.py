"""RealDocker - 真實 Docker Engine 服務實作。"""

import docker
import requests

from app.ports.docker_port import DockerPort


class RealDocker(DockerPort):
    """真實 Docker adapter，操作本機 Docker Engine。"""

    def __init__(self, mysql_network_host: str, mysql_network_port: int):
        self._mysql_network_host = mysql_network_host
        self._mysql_network_port = mysql_network_port
        self._client = docker.from_env()
        self._available_override: bool | None = None
        self._http_overrides: dict[int, bool] = {}
        self._check_http_global_override: bool | None = None
        self._container_overrides: dict[str, bool] = {}
        self._created_containers: list[str] = []

    def run_wordpress_container(
        self,
        db_host: str,
        db_name: str,
        db_user: str,
        db_password: str,
    ) -> dict:
        """啟動真實 WordPress Docker 容器。

        注意：db_host 參數會被覆寫為 self._mysql_network_host，
        因為 WordPress 容器內的 localhost 指向容器自己，不是 Host Machine。
        """
        actual_db_host = f"{self._mysql_network_host}:{self._mysql_network_port}"

        container = self._client.containers.run(
            image="wordpress:latest",
            detach=True,
            environment={
                "WORDPRESS_DB_HOST": actual_db_host,
                "WORDPRESS_DB_NAME": db_name,
                "WORDPRESS_DB_USER": db_user,
                "WORDPRESS_DB_PASSWORD": db_password,
            },
            ports={"80/tcp": None},
        )

        container.reload()
        port_bindings = container.attrs["NetworkSettings"]["Ports"]["80/tcp"]
        host_port = int(port_bindings[0]["HostPort"])

        self._created_containers.append(container.id)

        return {
            "container_id": container.id,
            "container_port": host_port,
        }

    def is_available(self) -> bool:
        """檢查 Docker Engine 是否運行中。尊重 _available_override。"""
        if self._available_override is not None:
            return self._available_override
        try:
            self._client.ping()
            return True
        except Exception:
            return False

    def is_container_running(self, container_id: str) -> bool:
        """檢查指定容器是否正在運行。尊重 _container_overrides。"""
        if container_id in self._container_overrides:
            return self._container_overrides[container_id]
        try:
            container = self._client.containers.get(container_id)
            return container.status == "running"
        except docker.errors.NotFound:
            return False
        except Exception:
            return False

    def check_http(self, port: int) -> bool:
        """透過 port 檢查 HTTP 是否可存取（帶重試）。尊重 overrides。"""
        if self._check_http_global_override is not None:
            return self._check_http_global_override
        if port in self._http_overrides:
            return self._http_overrides[port]
        import time

        max_retries = 10
        for attempt in range(max_retries):
            try:
                resp = requests.get(
                    f"http://localhost:{port}/",
                    timeout=5,
                    allow_redirects=True,
                )
                if resp.status_code in (200, 301, 302):
                    return True
            except requests.ConnectionError:
                pass
            if attempt < max_retries - 1:
                time.sleep(2)
        return False

    # === 測試用方法 ===

    def set_available(self, available: bool) -> None:
        """設定 Docker Engine 可用狀態覆寫（Given 步驟使用）。"""
        self._available_override = available

    def set_check_http_result(self, port: int, result: bool) -> None:
        """覆寫特定 port 的 HTTP 健康檢查結果（Given 步驟使用）。"""
        self._http_overrides[port] = result

    def set_check_http_global_override(self, result: bool) -> None:
        """覆寫所有 port 的 HTTP 健康檢查結果（Given 步驟使用）。"""
        self._check_http_global_override = result

    def register_container(
        self, container_id: str, port: int, running: bool = True,
    ) -> None:
        """註冊虛擬容器狀態覆寫（Given 步驟使用，不建立真實容器）。

        同時設定該 port 的 HTTP 健康檢查覆寫，
        避免對不存在的虛擬容器發送真實 HTTP 請求。
        """
        self._container_overrides[container_id] = running
        self._http_overrides[port] = running

    def cleanup(self) -> None:
        """清理場景中建立的容器。"""
        for container_id in self._created_containers:
            try:
                container = self._client.containers.get(container_id)
                container.stop(timeout=5)
                container.remove(force=True)
            except docker.errors.NotFound:
                pass
            except Exception:
                pass
        self._created_containers.clear()
        self._available_override = None
        self._http_overrides.clear()
        self._check_http_global_override = None
        self._container_overrides.clear()
