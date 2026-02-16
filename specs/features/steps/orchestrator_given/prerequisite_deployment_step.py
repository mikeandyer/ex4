"""Prerequisite Given Step: 已建立的網站已完成部署前置步驟至指定階段。"""

from behave import given


# 部署流程步驟順序
_STEP_ORDER = [
    "PROVISION_INFRASTRUCTURE",
    "INSTALL_WORDPRESS",
    "CONFIGURE_WORDPRESS",
    "CONFIGURE_DNS",
]

# 推進 PROVISION_INFRASTRUCTURE 的預設參數
_DEFAULT_INFRA_PARAMS = {
    "cpu": 2,
    "memory": "4GB",
    "storage": "20GB",
    "infra_type": "kubernetes",
}


@given('已建立的網站 "{website_name}" 已完成部署前置步驟至 {target_step}')
def step_impl(context, website_name, target_step):
    """依序呼叫 Domain Services 推進網站部署狀態至 target_step。"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    if target_step not in _STEP_ORDER:
        raise ValueError(f"未知的部署步驟: {target_step}")

    # 先執行 StartDeployment
    context.services.start_deployment.execute(website_id)

    # 依序執行到目標步驟（含）
    steps_to_run = _STEP_ORDER[:_STEP_ORDER.index(target_step) + 1]

    for step in steps_to_run:
        if step == "PROVISION_INFRASTRUCTURE":
            context.services.provision_infrastructure.execute(
                website_id, **_DEFAULT_INFRA_PARAMS,
            )
        elif step == "INSTALL_WORDPRESS":
            context.services.install_wordpress.execute(website_id)
            # Sub-services 設定容器欄位（db_name, container_id, container_port, wp_status）
            # 供下游 ConfigureDNS 子管線使用
            context.services.create_database.execute(website_id)
            context.services.deploy_wordpress_container.execute(website_id)
            context.services.verify_installation.execute(website_id)
        elif step == "CONFIGURE_WORDPRESS":
            context.services.configure_wordpress.execute(website_id)
        elif step == "CONFIGURE_DNS":
            context.services.configure_dns.execute(website_id)
