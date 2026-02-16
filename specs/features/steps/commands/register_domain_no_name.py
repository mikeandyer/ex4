from behave import when


@when('用戶 "{user_name}" 註冊網域但未提供名稱')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.post(
        "/api/v1/domains",
        headers={"Authorization": f"Bearer {token}"},
        json={},
    )
    context.last_response = response
