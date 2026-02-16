import pytest
from datetime import datetime
from deployment_log import DeploymentLog


class TestDeploymentLogInit:
    """測試建構子：物件一出生就必須滿足所有侷限"""

    def test_initial_state(self):
        ts = datetime(2026, 2, 10, 12, 0, 0)
        log = DeploymentLog("PROVISION_INFRASTRUCTURE", "running", "開始配置基礎設施", ts)
        assert log.step_name == "PROVISION_INFRASTRUCTURE"
        assert log.status == "running"
        assert log.message == "開始配置基礎設施"
        assert log.timestamp == ts

    def test_all_valid_statuses(self):
        ts = datetime.now()
        for status in ["running", "completed", "failed"]:
            log = DeploymentLog("step", status, "msg", ts)
            assert log.status == status


class TestDeploymentLogInitConstraintViolation:
    """測試違反侷限：status 必須為 {running, completed, failed} 之一"""

    def test_invalid_status_should_raise(self):
        ts = datetime.now()
        with pytest.raises(ValueError):
            DeploymentLog("step", "invalid", "msg", ts)

    def test_empty_status_should_raise(self):
        ts = datetime.now()
        with pytest.raises(ValueError):
            DeploymentLog("step", "", "msg", ts)


class TestDeploymentLogRecord:
    """測試 record：更新日誌內容"""

    def test_record_updates_fields(self):
        ts = datetime(2026, 2, 10, 12, 0, 0)
        log = DeploymentLog("PROVISION_INFRASTRUCTURE", "running", "開始", ts)

        log.record("INSTALL_WORDPRESS", "completed", "安裝完成")
        assert log.step_name == "INSTALL_WORDPRESS"
        assert log.status == "completed"
        assert log.message == "安裝完成"
        assert log.timestamp != ts  # timestamp 已更新

    def test_record_invalid_status_should_raise(self):
        ts = datetime.now()
        log = DeploymentLog("step", "running", "msg", ts)
        with pytest.raises(ValueError):
            log.record("step", "invalid_status", "msg")
