"""RealNginx - 真實 Nginx 反向代理服務實作（Testcontainers + Docker SDK）。"""

import os
import textwrap

import docker

from app.ports.nginx_port import NginxPort


class RealNginx(NginxPort):
    """真實 Nginx adapter，透過 Docker SDK 操作 Testcontainer 中的 Nginx。

    - is_available: 檢查 Nginx 容器是否運行中
    - route_exists: 檢查 conf.d/ 目錄中是否有對應的 .conf 檔案
    - create_route: 寫入 .conf 檔案到 volume mount 目錄，然後 nginx -s reload
    """

    def __init__(self, container_id: str, conf_dir: str):
        """
        Args:
            container_id: Nginx Testcontainer 的 Docker container ID
            conf_dir: Host 上的 temp dir，已 volume mount 到容器的 /etc/nginx/conf.d/
        """
        self._container_id = container_id
        self._conf_dir = conf_dir
        self._client = docker.from_env()
        self._available_override: bool | None = None
        self._existing_routes: set[str] = set()
        self._created_conf_files: list[str] = []

    def is_available(self) -> bool:
        """檢查 Nginx 容器是否運行中。尊重 _available_override。"""
        if self._available_override is not None:
            return self._available_override
        try:
            container = self._client.containers.get(self._container_id)
            return container.status == "running"
        except Exception:
            return False

    def route_exists(self, subdomain: str) -> bool:
        """檢查指定 subdomain 的 server block 是否已存在。"""
        if subdomain in self._existing_routes:
            return True
        conf_path = os.path.join(self._conf_dir, f"{subdomain}.conf")
        return os.path.exists(conf_path)

    def create_route(self, subdomain: str, container_port: int, base_domain: str) -> str:
        """建立 Nginx server block 設定，reload Nginx，回傳 proxy_config_path。"""
        server_name = f"{subdomain}.{base_domain}"
        conf_content = textwrap.dedent(f"""\
            server {{
                listen 80;
                server_name {server_name};

                location / {{
                    proxy_pass http://host.docker.internal:{container_port};
                    proxy_set_header Host $host;
                    proxy_set_header X-Real-IP $remote_addr;
                    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
                    proxy_set_header X-Forwarded-Proto $scheme;
                }}
            }}
        """)

        conf_filename = f"{subdomain}.conf"
        conf_path = os.path.join(self._conf_dir, conf_filename)
        with open(conf_path, "w") as f:
            f.write(conf_content)

        self._created_conf_files.append(conf_filename)

        # Reload Nginx to pick up new config
        try:
            container = self._client.containers.get(self._container_id)
            container.exec_run("nginx -s reload")
        except Exception:
            pass

        proxy_config_path = f"/etc/nginx/conf.d/{conf_filename}"
        return proxy_config_path

    # === 測試用方法 ===

    def set_available(self, available: bool) -> None:
        """設定 Nginx 可用狀態覆寫（Given 步驟使用）。"""
        self._available_override = available

    def add_existing_route(self, subdomain: str) -> None:
        """預設已存在的路由（Given 步驟使用）。"""
        self._existing_routes.add(subdomain)

    def cleanup(self) -> None:
        """刪除場景中建立的 .conf 檔案，reload Nginx，重設 override 旗標。"""
        had_files = len(self._created_conf_files) > 0
        for conf_filename in self._created_conf_files:
            conf_path = os.path.join(self._conf_dir, conf_filename)
            try:
                os.remove(conf_path)
            except FileNotFoundError:
                pass
        self._created_conf_files.clear()
        self._existing_routes.clear()

        # Reload Nginx after removing configs
        if had_files:
            try:
                container = self._client.containers.get(self._container_id)
                container.exec_run("nginx -s reload")
            except Exception:
                pass

        self._available_override = None
