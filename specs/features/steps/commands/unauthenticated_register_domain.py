from behave import when


@when('未認證用戶註冊網域 "{domain}"')
def step_impl(context, domain):
    # 不帶 Authorization header
    response = context.api_client.post(
        "/api/v1/domains",
        json={"domain": domain},
    )
    context.last_response = response
