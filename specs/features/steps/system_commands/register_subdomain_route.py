# specs/features/steps/system_commands/register_subdomain_route.py

from behave import when


@when('系統對網站 "{website_id}" 註冊子網域路由')
def step_impl(context, website_id):

    service = context.services.register_subdomain_route

    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
