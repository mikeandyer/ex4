from behave import when


@when('user "{user_name}" permanently deletes website with id "{website_id}"')
def step_impl(context, user_name, website_id):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.delete(
        f"/api/v1/websites/{website_id}",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
