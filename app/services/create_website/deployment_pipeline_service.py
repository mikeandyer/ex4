"""DeploymentPipelineService - Orchestrator Service。

串接所有部署相關 Domain Services，執行完整部署流程：
StartDeployment → ProvisionInfrastructure → InstallWordPress → ConfigureWordPress → ConfigureDNS
若任何步驟失敗，呼叫 HandleDeploymentFailure 記錄錯誤。
"""


class DeploymentPipelineService:
    """部署流程編排器 — 串接所有部署相關 Domain Services。"""

    def __init__(
        self,
        start_deployment,
        provision_infrastructure,
        install_wordpress,
        configure_wordpress,
        configure_dns,
        handle_deployment_failure,
    ):
        self.start_deployment = start_deployment
        self.provision_infrastructure = provision_infrastructure
        self.install_wordpress = install_wordpress
        self.configure_wordpress = configure_wordpress
        self.configure_dns = configure_dns
        self.handle_deployment_failure = handle_deployment_failure

    def execute(
        self,
        website_id: str,
        cpu: int,
        memory: str,
        storage: str,
        infrastructure_type: str,
    ) -> None:
        """執行完整部署流程。

        同步編排：按順序呼叫各 Domain Service。
        若任何步驟失敗，呼叫 HandleDeploymentFailure 記錄錯誤後正常返回。
        """
        current_step = None
        try:
            self.start_deployment.execute(website_id)

            current_step = "PROVISION_INFRASTRUCTURE"
            self.provision_infrastructure.execute(
                website_id, cpu, memory, storage, infrastructure_type,
            )

            current_step = "INSTALL_WORDPRESS"
            self.install_wordpress.execute(website_id)

            current_step = "CONFIGURE_WORDPRESS"
            self.configure_wordpress.execute(website_id)

            current_step = "CONFIGURE_DNS"
            self.configure_dns.execute(website_id)

        except Exception as e:
            if current_step:
                self.handle_deployment_failure.execute(
                    website_id=website_id,
                    failed_step=current_step,
                    error_message=str(e),
                )
