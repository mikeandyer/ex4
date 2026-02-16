from behave import when


@when('未認證用戶查詢訂閱資訊')
def step_impl(context):
    # 不帶 Authorization header
    response = context.api_client.get(
        "/api/v1/billing/subscription",
    )
    context.last_response = response
