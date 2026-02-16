# specs/features/steps/aggregate_given/docker_engine_status.py

from behave import given


@given('Docker Engine 狀態為 "{status}"')
def step_impl(context, status):

    if status == "unavailable":
        context.external.docker.set_available(False)
    else:
        context.external.docker.set_available(True)
