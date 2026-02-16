from behave import when


@when('unauthenticated user permanently deletes website "{website_name}"')
def step_impl(context, website_name):
    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    # 不帶 Authorization header
    response = context.api_client.delete(
        f"/api/v1/websites/{website_id}",
    )
    context.last_response = response
