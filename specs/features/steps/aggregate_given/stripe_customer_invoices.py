from behave import given


@given('Stripe 有以下客戶 "{customer_id}" 的發票：')
def step_impl(context, customer_id):
    fake_stripe = context.fake_stripe

    invoices = []
    for row in context.table:
        invoices.append({
            "invoice_id": row["invoice_id"],
            "amount": int(row["amount"]),
            "currency": row.get("currency", "usd"),
            "status": row["status"],
            "created_at": row.get("created_at", row.get("created", "")),
        })

    fake_stripe.set_customer_invoices(customer_id, invoices)
