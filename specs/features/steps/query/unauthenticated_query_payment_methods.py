from behave import when


@when('未認證用戶查詢付款方式')
def step_impl(context):
    # 不帶 Authorization header
    response = context.api_client.get(
        "/api/v1/billing/payment-methods",
    )
    context.last_response = response
