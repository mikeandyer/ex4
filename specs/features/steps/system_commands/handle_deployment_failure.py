# specs/features/steps/system_commands/handle_deployment_failure.py

from behave import when, use_step_matcher

use_step_matcher('re')


@when('系統對網站 "(?P<website_id>[^"]+)" 處理部署失敗，步驟 "(?P<failed_step>[^"]*)"，原因 "(?P<error_message>[^"]*)"')
def step_impl(context, website_id, failed_step, error_message):
    """[事件風暴部位: System Command - HandleDeploymentFailure]"""
    service = context.services.handle_deployment_failure

    try:
        result = service.execute(
            website_id=website_id,
            failed_step=failed_step,
            error_message=error_message,
        )
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None


use_step_matcher('parse')
