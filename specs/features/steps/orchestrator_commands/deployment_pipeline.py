"""Bridge Command Step: 系統對已建立的網站執行部署流程。"""

from behave import when


@when('系統對已建立的網站 "{website_name}" 執行部署流程，CPU {cpu:d} 核、記憶體 "{memory}"、儲存 "{storage}"，類型 "{infra_type}"')
def step_impl(context, website_name, cpu, memory, storage, infra_type):
    """[事件風暴部位: Orchestrator Command - DeploymentPipeline]"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    service = context.services.deployment_pipeline
    try:
        result = service.execute(
            website_id=website_id,
            cpu=cpu,
            memory=memory,
            storage=storage,
            infrastructure_type=infra_type,
        )
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
