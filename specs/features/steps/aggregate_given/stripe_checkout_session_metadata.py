from behave import given


@given('Stripe 結帳會話 "{session_id}" 包含 metadata：')
def step_impl(context, session_id):
    fake_stripe = context.fake_stripe

    # 從 DataTable 讀取 metadata field-value
    metadata = {}
    for row in context.table:
        key = row["field"]
        value = row["value"]

        # 解析特殊引用："{name} 的用戶 id"
        if "的用戶 id" in value:
            ref_name = value.replace(" 的用戶 id", "")
            value = context.ids.get(ref_name, value)

        metadata[key] = value

    fake_stripe.set_checkout_session_metadata(session_id, metadata)
