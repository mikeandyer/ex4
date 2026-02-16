# specs/features/steps/aggregate_given/nginx_status.py

from behave import given


@given('共享 Nginx 狀態為 "{status}"')
def step_impl(context, status):

    if status == "unavailable":
        context.external.nginx.set_available(False)
    else:
        context.external.nginx.set_available(True)
