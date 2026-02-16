from behave import when


@when('用戶 "{user_name}" 驗證網域 "{domain}" 的 DNS')
def step_impl(context, user_name, domain):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    if domain not in context.ids:
        raise KeyError(f"找不到網域 '{domain}' 的 ID")

    user_id = context.ids[user_name]
    domain_id = context.ids[domain]
    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.post(
        f"/api/v1/domains/{domain_id}/verify-dns",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
