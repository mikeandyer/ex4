import json

from behave import when


@when('Stripe 發送 "checkout.session.completed" 事件，會話為 "{session_id}"')
def step_impl(context, session_id):
    # 從 fake_stripe 取得 checkout session metadata
    metadata = {}
    if hasattr(context, "fake_stripe"):
        metadata = context.fake_stripe.get_checkout_session(session_id) or {}

    payload = json.dumps({
        "type": "checkout.session.completed",
        "data": {
            "object": {
                "id": session_id,
                "subscription": f"sub_from_{session_id}",
                "customer": metadata.get("customer_id", "cus_unknown"),
                "metadata": metadata,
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
