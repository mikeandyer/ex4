from behave import when


@when('user "{user_name}" queries website "{website_name}"')
def step_impl(context, user_name, website_name):
    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    # 取得 JWT Token
    token = context.memo.get(f"{user_name}_token")
    if not token:
        raise KeyError(f"找不到用戶 '{user_name}' 的 JWT Token")

    # 調用 HTTP GET API
    response = context.api_client.get(
        f"/api/v1/websites/{website_id}",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
