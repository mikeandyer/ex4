import json

from behave import when


@when('Stripe 發送事件類型為 "{event_type}" 的 webhook')
def step_impl(context, event_type):
    payload = json.dumps({
        "type": event_type,
        "data": {"object": {}},
    })

    response = context.api_client.post(
        "/api/v1/billing/webhook",
        content=payload,
        headers={
            "Content-Type": "application/json",
            "Stripe-Signature": "valid_test_signature",
        },
    )
    context.last_response = response
