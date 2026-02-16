"""ConfigureDNSPipeline - Orchestrator（ConfigureDNS 子管線）。

串接 ConfigureDNS 子系統的 Domain Services，執行完整 DNS 設定流程：
CreateDNSRecord → RegisterSubdomainRoute → VerifyDNSAccess
若任何步驟失敗，拋出例外由父層 DeploymentPipeline 的 HandleDeploymentFailure 處理。
"""


class ConfigureDNSPipeline:
    """ConfigureDNS 子管線編排器。"""

    def __init__(
        self,
        create_dns_record,
        register_subdomain_route,
        verify_dns_access,
    ):
        self.create_dns_record = create_dns_record
        self.register_subdomain_route = register_subdomain_route
        self.verify_dns_access = verify_dns_access

    def execute(self, website_id: str) -> None:
        """執行 ConfigureDNS 子管線。"""
        self.create_dns_record.execute(website_id)
        self.register_subdomain_route.execute(website_id)
        self.verify_dns_access.execute(website_id)
