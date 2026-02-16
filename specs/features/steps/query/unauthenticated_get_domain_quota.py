from behave import when


@when('未認證用戶查詢網域配額')
def step_impl(context):
    # 不帶 Authorization header
    response = context.api_client.get(
        "/api/v1/domains/quota",
    )
    context.last_response = response
