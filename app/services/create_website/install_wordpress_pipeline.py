"""InstallWordPressPipeline - Orchestrator（InstallWordPress 子管線）。

串接 InstallWordPress 子系統的 Domain Services，執行完整安裝流程：
CreateDatabase → DeployWordPressContainer → VerifyInstallation
若任何步驟失敗，拋出例外由父層 DeploymentPipeline 的 HandleDeploymentFailure 處理。
"""


class InstallWordPressPipeline:
    """InstallWordPress 子管線編排器。"""

    def __init__(
        self,
        create_database,
        deploy_wordpress_container,
        verify_installation,
    ):
        self.create_database = create_database
        self.deploy_wordpress_container = deploy_wordpress_container
        self.verify_installation = verify_installation

    def execute(self, website_id: str) -> None:
        """執行 InstallWordPress 子管線。"""
        self.create_database.execute(website_id)
        self.deploy_wordpress_container.execute(website_id)
        self.verify_installation.execute(website_id)
