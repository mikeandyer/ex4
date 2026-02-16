from behave import when


@when('用戶 "{user_name}" 查詢付款方式')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.get(
        "/api/v1/billing/payment-methods",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response

    # 若成功，存入 query_result
    if response.status_code == 200:
        context.query_result = response.json().get("data")
