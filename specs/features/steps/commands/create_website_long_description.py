from behave import when


@when('user "{user_name}" creates a website with a description of {count:d} words')
def step_impl(context, user_name, count):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    # 產生指定字數的描述
    long_description = " ".join(["word"] * count)

    response = context.api_client.post(
        "/api/v1/websites",
        headers={"Authorization": f"Bearer {token}"},
        json={"name": "Test Site", "description": long_description},
    )
    context.last_response = response
