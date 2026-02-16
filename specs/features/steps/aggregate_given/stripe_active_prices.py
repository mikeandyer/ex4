from behave import given


@given('Stripe 有以下有效價格：')
def step_impl(context):
    fake_stripe = context.fake_stripe

    prices = []
    for row in context.table:
        prices.append({
            "price_id": row["price_id"],
            "product_name": row["product_name"],
            "amount": int(row["amount"]),
            "currency": row["currency"],
            "interval": row["interval"],
        })

    fake_stripe.set_prices(prices)
