import json

from behave import when


@when('Stripe 發送 "customer.subscription.updated" 事件，訂閱 "{subscription_id}" 狀態為 "{status}"')
def step_impl(context, subscription_id, status):
    payload = json.dumps({
        "type": "customer.subscription.updated",
        "data": {
            "object": {
                "id": subscription_id,
                "status": status,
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
