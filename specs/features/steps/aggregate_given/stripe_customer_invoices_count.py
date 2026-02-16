from behave import given


@given('Stripe 有 {count:d} 筆客戶 "{customer_id}" 的發票')
def step_impl(context, count, customer_id):
    fake_stripe = context.fake_stripe

    # 建立指定數量的測試發票
    invoices = []
    for i in range(count):
        invoices.append({
            "invoice_id": f"inv_{i + 1:03d}",
            "amount": 1500,
            "currency": "usd",
            "status": "paid",
            "created_at": f"2024-01-{(i % 28) + 1:02d}T00:00:00Z",
        })

    fake_stripe.set_customer_invoices(customer_id, invoices)
