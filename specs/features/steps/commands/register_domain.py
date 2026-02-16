from behave import when


@when('用戶 "{user_name}" 註冊網域 "{domain}"')
def step_impl(context, user_name, domain):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.post(
        "/api/v1/domains",
        headers={"Authorization": f"Bearer {token}"},
        json={"domain": domain},
    )
    context.last_response = response
