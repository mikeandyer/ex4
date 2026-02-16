from behave import given


@given('Stripe 有以下客戶 "{customer_id}" 的付款方式：')
def step_impl(context, customer_id):
    fake_stripe = context.fake_stripe

    payment_methods = []
    for row in context.table:
        payment_methods.append({
            "id": row.get("id", row.get("payment_method_id", "")),
            "brand": row["brand"],
            "last4": row["last4"],
            "exp_month": int(row["exp_month"]),
            "exp_year": int(row["exp_year"]),
            "is_default": row.get("is_default", "false").lower() == "true",
        })

    fake_stripe.set_customer_payment_methods(customer_id, payment_methods)
