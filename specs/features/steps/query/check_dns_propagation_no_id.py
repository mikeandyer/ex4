from behave import when


@when('用戶 "{user_name}" 檢查 DNS 傳播但未提供網域 ID')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.post(
        "/api/v1/domains//check-dns",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
