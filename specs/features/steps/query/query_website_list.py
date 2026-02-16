from behave import when


@when('user "{user_name}" queries their website list')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先在 Given 步驟中建立用戶")

    token = context.memo.get(f"{user_name}_token")
    if not token:
        raise KeyError(f"找不到用戶 '{user_name}' 的 JWT Token")

    response = context.api_client.get(
        "/api/v1/websites",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
