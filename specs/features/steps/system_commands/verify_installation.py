# specs/features/steps/system_commands/verify_installation.py

from behave import when


@when('系統對網站 "{website_id}" 驗證 WordPress 安裝')
def step_impl(context, website_id):
    """[事件風暴部位: System Command - VerifyInstallation]"""
    service = context.services.verify_installation

    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
