from behave import when


@when('user "{user_name}" permanently deletes website without id')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    # 不提供 website_id，呼叫 DELETE /api/v1/websites/
    response = context.api_client.delete(
        "/api/v1/websites/",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
