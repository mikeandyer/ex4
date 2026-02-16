# specs/features/steps/aggregate_given/cloudflare_tunnel_status.py

from behave import given


@given('Cloudflare Tunnel 狀態為 "{status}"')
def step_impl(context, status):

    if status == "unavailable":
        context.external.dns.set_tunnel_available(False)
    else:
        context.external.dns.set_tunnel_available(True)
