"""Error Message Then Step: 操作失敗且錯誤訊息包含指定文字。"""

from behave import then


@then('操作失敗，錯誤訊息包含 "{expected_message}"')
def step_impl(context, expected_message):


    assert context.last_error is not None, (
        "預期操作失敗，但操作成功了"
    )
    actual_message = str(context.last_error)
    assert expected_message in actual_message, (
        f"預期錯誤訊息包含 '{expected_message}'，"
        f"實際為 '{actual_message}'"
    )
