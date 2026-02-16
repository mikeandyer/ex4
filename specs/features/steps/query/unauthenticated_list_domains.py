from behave import when


@when('未認證用戶查詢網域列表')
def step_impl(context):
    # 不帶 Authorization header
    response = context.api_client.get(
        "/api/v1/domains",
    )
    context.last_response = response
