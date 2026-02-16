# specs/features/steps/aggregate_given/cloudflare_api_status.py

from behave import given


@given('Cloudflare API 狀態為 "{status}"')
def step_impl(context, status):

    if status == "auth_failed":
        context.external.dns.set_auth_status(False)
    else:
        context.external.dns.set_auth_status(True)
