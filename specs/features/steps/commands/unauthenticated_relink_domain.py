from behave import when


@when('未認證用戶將網域 "{domain}" 移轉至網站 "{website_name}"')
def step_impl(context, domain, website_name):
    if domain not in context.ids:
        raise KeyError(f"找不到網域 '{domain}' 的 ID")
    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    domain_id = context.ids[domain]
    website_id = context.ids[website_name]

    # 不帶 Authorization header
    response = context.api_client.post(
        f"/api/v1/domains/{domain_id}/relink",
        json={"new_website_id": website_id},
    )
    context.last_response = response
