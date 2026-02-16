"""Bridge Command Step: 系統對已建立的網站執行 InstallWordPress 子管線。"""

from behave import when


@when('系統對已建立的網站 "{website_name}" 執行 InstallWordPress 子管線')
def step_impl(context, website_name):


    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    service = context.services.install_wordpress_pipeline
    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
