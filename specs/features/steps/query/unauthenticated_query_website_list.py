from behave import when


@when('unauthenticated user queries their website list')
def step_impl(context):
    response = context.api_client.get("/api/v1/websites")
    context.last_response = response
