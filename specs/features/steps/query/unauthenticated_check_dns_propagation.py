from behave import when


@when('未認證用戶檢查網域 "{domain}" 的 DNS 傳播')
def step_impl(context, domain):
    if domain not in context.ids:
        raise KeyError(f"找不到網域 '{domain}' 的 ID")

    domain_id = context.ids[domain]

    # 不帶 Authorization header
    response = context.api_client.post(
        f"/api/v1/domains/{domain_id}/check-dns",
    )
    context.last_response = response
