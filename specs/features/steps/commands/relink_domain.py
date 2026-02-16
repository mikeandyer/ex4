from behave import given, when


@given('用戶 "{user_name}" 將網域 "{domain}" 移轉至網站 "{website_name}"')
@when('用戶 "{user_name}" 將網域 "{domain}" 移轉至網站 "{website_name}"')
def step_impl(context, user_name, domain, website_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    if domain not in context.ids:
        raise KeyError(f"找不到網域 '{domain}' 的 ID")
    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    user_id = context.ids[user_name]
    domain_id = context.ids[domain]
    website_id = context.ids[website_name]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.post(
        f"/api/v1/domains/{domain_id}/relink",
        headers={"Authorization": f"Bearer {token}"},
        json={"new_website_id": website_id},
    )
    context.last_response = response
