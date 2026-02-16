from behave import when


@when('未認證用戶以 price_id "{price_id}" 建立結帳會話')
def step_impl(context, price_id):
    # 不帶 Authorization header
    response = context.api_client.post(
        "/api/v1/billing/checkout-sessions",
        json={"price_id": price_id},
    )
    context.last_response = response
