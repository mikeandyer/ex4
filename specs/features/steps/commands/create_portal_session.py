from behave import when


@when('用戶 "{user_name}" 建立帳務管理入口會話')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.post(
        "/api/v1/billing/portal-sessions",
        headers={"Authorization": f"Bearer {token}"},
        json={},
    )
    context.last_response = response
