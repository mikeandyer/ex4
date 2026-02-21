# Success-Failure-Handler Patterns (fastapi-python)

## Pattern 1: 操作成功

```python
from behave import then


@then("操作成功")
def step_impl(context):
    response = context.last_response

    # 驗證 HTTP status code 為 2XX
    assert response.status_code in [200, 201, 204], \
        f"預期成功（2XX），實際 {response.status_code}: {response.text}"
```

---

## Pattern 2: 操作失敗

```python
from behave import then


@then("操作失敗")
def step_impl(context):
    response = context.last_response

    # 驗證 HTTP status code 為 4XX
    assert response.status_code >= 400 and response.status_code < 500, \
        f"預期失敗（4XX），實際 {response.status_code}: {response.text}"
```

---

## Error Message Verification

```python
from behave import then


@then('錯誤訊息應為 "{message}"')
def step_impl(context, message):
    response = context.last_response
    data = response.json()

    # 嘗試不同的錯誤訊息欄位名稱
    actual_message = data.get("message") or data.get("detail") or data.get("error")
    assert actual_message == message, \
        f"預期錯誤訊息 '{message}'，實際 '{actual_message}'"
```

---

## Complete Examples

### Example 1: 成功場景

```python
# ${STEP_DEFINITIONS_DIR}/common_then/success.py

from behave import then


@then("操作成功")
def step_impl(context):
    response = context.last_response
    assert response.status_code in [200, 201, 204], \
        f"預期成功（2XX），實際 {response.status_code}: {response.text}"
```

### Example 2: 失敗場景

```python
# ${STEP_DEFINITIONS_DIR}/common_then/failure.py

from behave import then


@then("操作失敗")
def step_impl(context):
    response = context.last_response
    assert response.status_code >= 400 and response.status_code < 500, \
        f"預期失敗（4XX），實際 {response.status_code}: {response.text}"
```

---

## Critical Rules Code Examples

### R1: 從 context.last_response 取得 response

```python
# ✅ 正確：從 context.last_response 取得
response = context.last_response
assert response.status_code in [200, 201, 204]

# ❌ 錯誤：重新調用 API
response = context.api_client.post(...)
assert response.status_code == 200
```

### R2: 成功使用 2XX 範圍驗證

```python
# ✅ 正確：接受多個成功狀態碼
assert response.status_code in [200, 201, 204]

# ⚠️ 也可以（如果確定只會回傳特定 code）
assert response.status_code == 200
```

### R3: 失敗使用 4XX 範圍驗證

```python
# ✅ 正確：驗證 4XX 範圍
assert response.status_code >= 400 and response.status_code < 500

# ⚠️ 也可以（如果確定只會回傳特定 code）
assert response.status_code == 400
```

### R4: 提供清晰的錯誤訊息

```python
# ✅ 正確：清晰的錯誤訊息
assert response.status_code in [200, 201, 204], \
    f"預期成功（2XX），實際 {response.status_code}: {response.text}"

# ❌ 錯誤：沒有訊息
assert response.status_code in [200, 201, 204]
```

### R5: 不在 Success-Failure-Handler 中驗證 response 內容

```python
# ✅ 正確：只驗證 status code
response = context.last_response
assert response.status_code in [200, 201, 204]

# ❌ 錯誤：驗證 response 內容
response = context.last_response
assert response.status_code == 200
data = response.json()
assert data["progress"] == 80  # 這是 ReadModel-Then-Handler 的工作
```

### R7: 錯誤訊息驗證是選填的

```python
@then("操作失敗")
def step_impl(context):
    response = context.last_response
    assert response.status_code >= 400 and response.status_code < 500
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── common_then/
    ├── success.py      # @then("操作成功")
    └── failure.py      # @then("操作失敗")
```

---

**文件建立日期**：2025-01-20
**文件版本**：E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + FastAPI TestClient
