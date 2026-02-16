import pytest
from website import Website


class TestWebsiteInit:
    """測試建構子：物件一出生就必須滿足所有侷限"""

    def test_initial_state(self):
        site = Website("My Site", "mysite", "tech")
        assert site.status == "PROVISIONING"
        assert site.name == "My Site"
        assert site.subdomain == "mysite"
        assert site.industry == "tech"
        assert site.current_step is None
        assert site.progress_percentage == 0
        assert site.wordpress_url is None
        assert site.wp_admin_url is None
        assert site.wp_admin_user is None
        assert site.wp_admin_password is None
        assert site.error_message is None
        assert site.deployment is None


class TestStartDeployment:
    """測試 startDeployment：PROVISIONING → DEPLOYING"""

    def test_start_deployment_from_provisioning(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        assert site.status == "DEPLOYING"
        assert site.deployment is not None  # 組合：建立 Deployment
        assert site.deployment.deployment_completed_at is None

    def test_start_deployment_from_deploying_should_raise(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()  # → DEPLOYING
        with pytest.raises(ValueError):
            site.start_deployment()

    def test_start_deployment_from_active_should_raise(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        site.complete_deployment("http://wp.test", "http://wp.test/admin", "admin", "pass")
        with pytest.raises(ValueError):
            site.start_deployment()

    def test_start_deployment_from_failed_should_raise(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        site.fail_deployment("infra error")
        with pytest.raises(ValueError):
            site.start_deployment()


class TestUpdateDeploymentProgress:
    """測試 updateDeploymentProgress：僅限 DEPLOYING 狀態"""

    def test_update_progress(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        site.update_deployment_progress("PROVISION_INFRASTRUCTURE", 25)
        assert site.current_step == "PROVISION_INFRASTRUCTURE"
        assert site.progress_percentage == 25

    def test_update_progress_multiple_steps(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        site.update_deployment_progress("PROVISION_INFRASTRUCTURE", 25)
        site.update_deployment_progress("INSTALL_WORDPRESS", 50)
        assert site.current_step == "INSTALL_WORDPRESS"
        assert site.progress_percentage == 50

    def test_update_progress_not_deploying_should_raise(self):
        site = Website("My Site", "mysite", "tech")
        with pytest.raises(ValueError):
            site.update_deployment_progress("PROVISION_INFRASTRUCTURE", 25)

    def test_update_progress_invalid_percentage_should_raise(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        with pytest.raises(ValueError):
            site.update_deployment_progress("PROVISION_INFRASTRUCTURE", -1)
        with pytest.raises(ValueError):
            site.update_deployment_progress("PROVISION_INFRASTRUCTURE", 101)


class TestCompleteDeployment:
    """測試 completeDeployment：DEPLOYING → ACTIVE"""

    def test_complete_deployment(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        site.complete_deployment("http://wp.test", "http://wp.test/admin", "admin", "pass123")
        assert site.status == "ACTIVE"
        assert site.progress_percentage == 100
        assert site.wordpress_url == "http://wp.test"
        assert site.wp_admin_url == "http://wp.test/admin"
        assert site.wp_admin_user == "admin"
        assert site.wp_admin_password == "pass123"
        assert site.deployment is not None
        assert site.deployment.deployment_completed_at is not None  # 組合：Deployment 已完成

    def test_complete_deployment_not_deploying_should_raise(self):
        site = Website("My Site", "mysite", "tech")
        with pytest.raises(ValueError):
            site.complete_deployment("http://wp.test", "http://wp.test/admin", "admin", "pass")


class TestFailDeployment:
    """測試 failDeployment：DEPLOYING → FAILED"""

    def test_fail_deployment(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        site.fail_deployment("基礎設施資源不足")
        assert site.status == "FAILED"
        assert site.error_message == "基礎設施資源不足"

    def test_fail_deployment_not_deploying_should_raise(self):
        site = Website("My Site", "mysite", "tech")
        with pytest.raises(ValueError):
            site.fail_deployment("some error")


class TestRetryDeployment:
    """測試 retryDeployment：FAILED → DEPLOYING"""

    def test_retry_deployment(self):
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        old_deployment = site.deployment
        site.fail_deployment("infra error")
        assert site.status == "FAILED"

        site.retry_deployment()
        assert site.status == "DEPLOYING"
        assert site.error_message is None
        assert site.progress_percentage == 0
        assert site.deployment is not None  # 組合：重建 Deployment
        assert site.deployment is not old_deployment  # 確認是新的 Deployment

    def test_retry_deployment_not_failed_should_raise(self):
        site = Website("My Site", "mysite", "tech")
        with pytest.raises(ValueError):
            site.retry_deployment()

    def test_retry_then_complete(self):
        """完整流程：部署 → 失敗 → 重試 → 成功"""
        site = Website("My Site", "mysite", "tech")
        site.start_deployment()
        site.fail_deployment("DNS error")
        site.retry_deployment()
        site.complete_deployment("http://wp.test", "http://wp.test/admin", "admin", "pass")
        assert site.status == "ACTIVE"
        assert site.progress_percentage == 100
