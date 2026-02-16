import pytest
from datetime import datetime
from deployment import Deployment
from deployment_log import DeploymentLog


class TestDeploymentInit:
    """測試建構子：物件一出生就必須滿足所有侷限"""

    def test_initial_state(self):
        started_at = datetime(2026, 2, 10, 12, 0, 0)
        deployment = Deployment(started_at)
        assert deployment.deployment_started_at == started_at
        assert deployment.deployment_completed_at is None
        assert deployment.logs == ()


class TestDeploymentStart:
    """測試 start：記錄部署啟動"""

    def test_start_with_website_id(self):
        started_at = datetime(2026, 2, 10, 12, 0, 0)
        deployment = Deployment(started_at)
        deployment.start("website-123")
        assert deployment.deployment_started_at is not None

    def test_start_empty_website_id_should_raise(self):
        started_at = datetime(2026, 2, 10, 12, 0, 0)
        deployment = Deployment(started_at)
        with pytest.raises(ValueError):
            deployment.start("")
        with pytest.raises(ValueError):
            deployment.start("   ")


class TestDeploymentComplete:
    """測試 complete：記錄部署完成時間"""

    def test_complete_sets_completed_at(self):
        started_at = datetime(2026, 2, 10, 12, 0, 0)
        deployment = Deployment(started_at)
        assert deployment.deployment_completed_at is None

        deployment.complete()
        assert deployment.deployment_completed_at is not None


class TestDeploymentLogs:
    """測試組合關係：Deployment 1:* DeploymentLog"""

    def test_add_log(self):
        started_at = datetime(2026, 2, 10, 12, 0, 0)
        deployment = Deployment(started_at)
        log = DeploymentLog("PROVISION_INFRASTRUCTURE", "running", "開始配置", datetime.now())
        deployment.add_log(log)
        assert len(deployment.logs) == 1
        assert deployment.logs[0].step_name == "PROVISION_INFRASTRUCTURE"

    def test_add_multiple_logs(self):
        started_at = datetime(2026, 2, 10, 12, 0, 0)
        deployment = Deployment(started_at)
        deployment.add_log(DeploymentLog("PROVISION_INFRASTRUCTURE", "running", "開始", datetime.now()))
        deployment.add_log(DeploymentLog("PROVISION_INFRASTRUCTURE", "completed", "完成", datetime.now()))
        deployment.add_log(DeploymentLog("INSTALL_WORDPRESS", "running", "開始安裝", datetime.now()))
        assert len(deployment.logs) == 3
