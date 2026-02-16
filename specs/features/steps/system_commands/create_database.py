# specs/features/steps/system_commands/create_database.py

from behave import when


@when('系統對網站 "{website_id}" 建立資料庫')
def step_impl(context, website_id):
    """[事件風暴部位: System Command - CreateDatabase]"""
    service = context.services.create_database

    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
