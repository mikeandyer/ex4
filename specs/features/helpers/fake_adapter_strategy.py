"""FakeAdapterStrategy - 全部使用 Fake 的策略。

這是預設策略，所有外部服務都使用 Fake 實作。
等同於 environment.py 原本的行為。
"""

from types import SimpleNamespace

from helpers.adapter_strategy import AdapterStrategy
from helpers.fake_infrastructure import FakeInfrastructure
from helpers.fake_wordpress import FakeWordPress
from helpers.fake_dns import FakeDNS
from helpers.fake_mysql import FakeMySQL
from helpers.fake_docker import FakeDocker
from helpers.fake_nginx import FakeNginx
from helpers.fake_http_health_check import FakeHttpHealthCheck
from helpers.fake_stripe import FakeStripe


class FakeAdapterStrategy(AdapterStrategy):
    """全部使用 Fake 的策略（預設）。"""

    def setup(self) -> None:
        """無操作。Fake 不需要 session 層級的初始化。"""
        pass

    def create_externals(self) -> SimpleNamespace:
        """建立全部 Fake 外部服務。"""
        return SimpleNamespace(
            infrastructure=FakeInfrastructure(),
            wordpress=FakeWordPress(),
            dns=FakeDNS(),
            mysql=FakeMySQL(),
            docker=FakeDocker(),
            nginx=FakeNginx(),
            http_health_check=FakeHttpHealthCheck(),
            stripe=FakeStripe(),
        )

    def cleanup_scenario(self, externals: SimpleNamespace) -> None:
        """無操作。Fake 不需要場景層級的清理。"""
        pass

    def teardown(self) -> None:
        """無操作。Fake 不需要 session 層級的清理。"""
        pass
