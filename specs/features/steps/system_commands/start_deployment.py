# specs/features/steps/system_commands/start_deployment.py

from behave import when


@when('系統接收 WebsiteCreated 並對網站 "{website_id}" 啟動部署')
def step_impl(context, website_id):
    """[事件風暴部位: System Command - StartDeployment]"""
    service = context.services.start_deployment

    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")  # 轉為 AssertionError → Behave 顯示 Failed（非 Error）
    except Exception as e:
        context.last_error = e
        context.last_result = None
