from behave import when


@when('未認證用戶刪除網域 "{domain}"')
def step_impl(context, domain):
    if domain not in context.ids:
        raise KeyError(f"找不到網域 '{domain}' 的 ID")

    domain_id = context.ids[domain]

    # 不帶 Authorization header
    response = context.api_client.delete(
        f"/api/v1/domains/{domain_id}",
    )
    context.last_response = response
