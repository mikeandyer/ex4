from behave import then


@then('the operation succeeds')
def step_impl(context):
    response = context.last_response
    assert response is not None, "沒有 HTTP response"
    assert response.status_code in [200, 201, 204], \
        f"預期成功（2XX），實際 {response.status_code}: {response.text}"
