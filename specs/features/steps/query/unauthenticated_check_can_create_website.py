from behave import when


@when('未認證用戶檢查是否可建立網站')
def step_impl(context):
    # 不帶 Authorization header
    response = context.api_client.get(
        "/api/v1/websites/can-create",
    )
    context.last_response = response
