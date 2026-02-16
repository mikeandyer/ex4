from behave import when


@when('user "{user_name}" creates a website without a name')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    # 不帶 name 欄位
    response = context.api_client.post(
        "/api/v1/websites",
        headers={"Authorization": f"Bearer {token}"},
        json={},
    )
    context.last_response = response
