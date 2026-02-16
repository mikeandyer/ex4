from behave import when


@when('未認證用戶偵測網域 "{domain}" 的 DNS 供應商')
def step_impl(context, domain):
    # 不帶 Authorization header
    response = context.api_client.get(
        "/api/v1/domains/detect-provider",
        params={"domain": domain},
    )
    context.last_response = response
