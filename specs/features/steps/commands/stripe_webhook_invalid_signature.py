import json

from behave import when


@when('Stripe 發送簽章無效的 webhook')
def step_impl(context):
    payload = json.dumps({
        "type": "checkout.session.completed",
        "data": {"object": {}},
    })

    response = context.api_client.post(
        "/api/v1/billing/webhook",
        content=payload,
        headers={
            "Content-Type": "application/json",
            "Stripe-Signature": "invalid_signature",
        },
    )
    context.last_response = response
