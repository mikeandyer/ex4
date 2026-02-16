from behave import given


@given('Stripe 無客戶 "{customer_id}" 的付款方式')
def step_impl(context, customer_id):
    fake_stripe = context.fake_stripe
    fake_stripe.set_customer_payment_methods(customer_id, [])
