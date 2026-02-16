from behave import given


@given('Stripe 無有效價格')
def step_impl(context):
    fake_stripe = context.fake_stripe
    fake_stripe.set_prices([])
