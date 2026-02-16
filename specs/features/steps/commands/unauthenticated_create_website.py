from behave import when


@when('unauthenticated user creates a website named "{website_name}"')
def step_impl(context, website_name):
    # 不帶 Authorization header
    response = context.api_client.post(
        "/api/v1/websites",
        json={"name": website_name},
    )
    context.last_response = response
