# specs/features/steps/system_commands/deploy_wordpress_container.py

from behave import when


@when('系統對網站 "{website_id}" 部署 WordPress 容器')
def step_impl(context, website_id):
    """[事件風暴部位: System Command - DeployWordPressContainer]"""
    service = context.services.deploy_wordpress_container

    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
