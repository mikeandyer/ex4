"""RealAdapterStrategy - 根據 infra.md 決策使用 Real Adapter 的策略。

使用 Testcontainers 啟動 MySQL 和 Nginx 容器，
MySQL、Docker、DNS、Nginx、HttpHealthCheck 使用真實實作，其他外部服務仍使用 Fake。
"""

import tempfile

from types import SimpleNamespace

from helpers.adapter_strategy import AdapterStrategy
from helpers.fake_infrastructure import FakeInfrastructure
from helpers.fake_wordpress import FakeWordPress
from app.adapters.real_http_health_check import RealHttpHealthCheck
from app.adapters.real_stripe import RealStripe


class RealAdapterStrategy(AdapterStrategy):
    """根據 infra.md 決策使用 Real Adapter 的策略。

    Real Adapters:
    - MysqlPort → RealMySQL (Testcontainers MySQL 8.0)
    - DockerPort → RealDocker (本機 Docker Engine)
    - DNSPort → RealDNS (Cloudflare Python SDK)
    - NginxPort → RealNginx (Docker SDK + Testcontainers Nginx)
    - HttpHealthCheckPort → RealHttpHealthCheck (httpx)
    - StripePort → RealStripe (Stripe Python SDK, Test Mode)

    Fake Adapters:
    - InfrastructurePort → FakeInfrastructure
    - WordPressPort → FakeWordPress
    """

    def __init__(self):
        # MySQL Testcontainer
        self._mysql_container = None
        self._mysql_host = None
        self._mysql_port = None
        self._mysql_root_password = "root_test_password"
        # Nginx Testcontainer
        self._nginx_container = None
        self._nginx_conf_dir = None

    def setup(self) -> None:
        """啟動 MySQL Testcontainer 和 Nginx Testcontainer，載入 .env 環境變數。"""
        # 載入 .env 環境變數（Cloudflare API Token 等）
        from dotenv import load_dotenv
        load_dotenv()

        # ── MySQL Testcontainer（per-session）──
        from testcontainers.mysql import MySqlContainer

        self._mysql_container = MySqlContainer(
            image="mysql:8.0",
            root_password=self._mysql_root_password,
        )
        self._mysql_container.start()

        self._mysql_host = self._mysql_container.get_container_host_ip()
        self._mysql_port = int(self._mysql_container.get_exposed_port(3306))

        # ── Nginx Testcontainer（per-session）──
        from testcontainers.core.container import DockerContainer

        self._nginx_conf_dir = tempfile.mkdtemp(prefix="nginx_conf_")
        self._nginx_container = (
            DockerContainer("nginx:latest")
            .with_volume_mapping(self._nginx_conf_dir, "/etc/nginx/conf.d/", mode="rw")
            .with_exposed_ports(80)
        )
        self._nginx_container.start()

    def create_externals(self) -> SimpleNamespace:
        """建立 Real + Fake 外部服務混合實例。"""
        from app.adapters.real_mysql import RealMySQL
        from app.adapters.real_docker import RealDocker
        from app.adapters.real_dns import RealDNS
        from app.adapters.real_nginx import RealNginx

        # 取得 Nginx 容器的 Docker container ID
        assert self._nginx_container is not None
        assert self._nginx_conf_dir is not None
        nginx_container_id = self._nginx_container.get_wrapped_container().id

        return SimpleNamespace(
            # Real Adapters
            mysql=RealMySQL(
                host=self._mysql_host,
                port=self._mysql_port,
                root_user="root",
                root_password=self._mysql_root_password,
            ),
            docker=RealDocker(
                mysql_network_host="host.docker.internal",
                mysql_network_port=self._mysql_port,
            ),
            dns=RealDNS(),
            nginx=RealNginx(
                container_id=nginx_container_id,
                conf_dir=self._nginx_conf_dir,
            ),
            http_health_check=RealHttpHealthCheck(),
            # Real Adapters (Billing sub-system)
            stripe=RealStripe(),
            # Fake Adapters（尚未決定 Real Adapter 技術）
            infrastructure=FakeInfrastructure(),
            wordpress=FakeWordPress(),
        )

    def cleanup_scenario(self, externals: SimpleNamespace) -> None:
        """清理場景中建立的真實資源。"""
        # 先清理 Docker 容器（依賴 MySQL）
        if hasattr(externals, "docker") and hasattr(externals.docker, "cleanup"):
            externals.docker.cleanup()
        # 清理 Nginx 設定檔
        if hasattr(externals, "nginx") and hasattr(externals.nginx, "cleanup"):
            externals.nginx.cleanup()
        # 清理 DNS 記錄
        if hasattr(externals, "dns") and hasattr(externals.dns, "cleanup"):
            externals.dns.cleanup()
        # 清理 HttpHealthCheck override 旗標
        if hasattr(externals, "http_health_check") and hasattr(externals.http_health_check, "cleanup"):
            externals.http_health_check.cleanup()
        # 清理 Stripe override 旗標
        if hasattr(externals, "stripe") and hasattr(externals.stripe, "cleanup"):
            externals.stripe.cleanup()
        # 最後清理 MySQL 資料庫
        if hasattr(externals, "mysql") and hasattr(externals.mysql, "cleanup"):
            externals.mysql.cleanup()

    def teardown(self) -> None:
        """關閉 MySQL 和 Nginx Testcontainers。"""
        if self._nginx_container:
            self._nginx_container.stop()
        if self._mysql_container:
            self._mysql_container.stop()
        # 清理 temp dir
        if self._nginx_conf_dir:
            import shutil
            try:
                shutil.rmtree(self._nginx_conf_dir, ignore_errors=True)
            except Exception:
                pass
