import json

from behave import when


@when('Stripe 發送 "customer.subscription.deleted" 事件，訂閱為 "{subscription_id}"')
def step_impl(context, subscription_id):
    payload = json.dumps({
        "type": "customer.subscription.deleted",
        "data": {
            "object": {
                "id": subscription_id,
            },
        },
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
