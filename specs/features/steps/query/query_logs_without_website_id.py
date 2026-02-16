from behave import when


@when('user "{user_name}" queries logs without websiteId')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    # 不帶 websiteId 呼叫 logs endpoint
    response = context.api_client.get(
        "/api/v1/websites/logs",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
