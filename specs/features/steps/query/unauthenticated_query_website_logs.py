from behave import when


@when('unauthenticated user queries logs for website "{website_name}"')
def step_impl(context, website_name):
    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    # 不帶 JWT Token 呼叫 API
    response = context.api_client.get(
        f"/api/v1/websites/{website_id}/logs",
    )
    context.last_response = response
