from behave import when


@when('user "{user_name}" creates a website named "{website_name}"')
def step_impl(context, user_name, website_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.post(
        "/api/v1/websites",
        headers={"Authorization": f"Bearer {token}"},
        json={"name": website_name},
    )
    context.last_response = response

    # 若成功，儲存 website ID 到 context
    if response.status_code in [200, 201]:
        data = response.json().get("data", {})
        if data.get("id"):
            context.ids[website_name] = data["id"]
