# Command-Handler Code Patterns (Python + Behave + FastAPI)

## 關鍵概念

### 1. 從 Context 取得 ID

```python
# 從 context.ids 取得用戶 ID
if user_name not in context.ids:
    raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先在 Given 步驟中建立用戶")
user_id = context.ids[user_name]
```

### 2. 產生 JWT Token

```python
# 使用 context.jwt_helper 產生 Token
token = context.jwt_helper.generate_token(user_id)
```

### 3. 構建 Request Body

**重要**：使用 **snake_case** 命名（Python 慣例）

```python
request_body = {
    "lesson_id": 1,        # snake_case
    "progress": 80
}
```

### 4. 執行 HTTP POST 請求

```python
response = context.api_client.post(
    "/api/v1/lesson-progress/update-video-progress",
    headers={"Authorization": f"Bearer {token}"},
    json=request_body
)
```

### 5. 儲存 response 到 context

```python
context.last_response = response
```

**重要**：不驗證 Response（不使用 `assert`），由 Then 步驟處理

---

## Pattern Examples (Python Behave)

### When + Command (現在執行的動作)

```gherkin
When 用戶 "Alice" 更新課程 1 的影片進度為 80%
```

```python
from behave import when


@when('用戶 "{user_name}" 更新課程 {lesson_id:d} 的影片進度為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    # 1. 從 context.ids 取得 user_id
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    # 2. 產生 Token
    token = context.jwt_helper.generate_token(user_id)

    # 3. 構建 Request Body（snake_case）
    request_body = {
        "lesson_id": lesson_id,
        "progress": progress
    }

    # 4. 執行 HTTP 請求
    response = context.api_client.post(
        "/api/v1/lesson-progress/update-video-progress",
        headers={"Authorization": f"Bearer {token}"},
        json=request_body
    )

    # 5. 儲存結果（不驗證）
    context.last_response = response
```

### 多參數 Command

```gherkin
When 用戶 "Alice" 建立訂單，配送地址為 "台北市信義區"，付款方式為 "信用卡"
```

```python
from behave import when


@when('用戶 "{user_name}" 建立訂單，配送地址為 "{address}"，付款方式為 "{payment_method}"')
def step_impl(context, user_name, address, payment_method):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    token = context.jwt_helper.generate_token(user_id)

    request_body = {
        "shipping_address": address,
        "payment_method": payment_method
    }

    response = context.api_client.post(
        "/api/v1/orders",
        headers={"Authorization": f"Bearer {token}"},
        json=request_body
    )

    context.last_response = response
```

### 有 Path Variable 的 Command

```gherkin
When 用戶 "Alice" 取消訂單 "ORDER-123"
```

```python
from behave import when


@when('用戶 "{user_name}" 取消訂單 "{order_id}"')
def step_impl(context, user_name, order_id):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.delete(
        f"/api/v1/orders/{order_id}",
        headers={"Authorization": f"Bearer {token}"}
    )

    context.last_response = response
```

### Given + Command (已完成的動作)

```gherkin
Given 用戶 "Alice" 已訂閱旅程 1
```

```python
from behave import given


@given('用戶 "{user_name}" 已訂閱旅程 {journey_id:d}')
def step_impl(context, user_name, journey_id):
    # 取得用戶 ID
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.post(
        "/api/v1/journey-subscriptions",
        headers={"Authorization": f"Bearer {token}"},
        json={"journey_id": journey_id}
    )

    # Given + Command 也儲存 response（以便需要時使用）
    context.last_response = response

    # 如果需要，可以從 response 中提取 ID
    if response.status_code in [200, 201]:
        data = response.json()
        # 儲存訂閱 ID（如果 API 有回傳）
        if "subscription_id" in data:
            context.ids[f"{user_name}_subscription_{journey_id}"] = data["subscription_id"]
```

---

## Critical Rules - Code Examples

### R1: Command 不驗證 Response

```python
# ✅ 正確：不驗證，只儲存
response = context.api_client.post(...)
context.last_response = response

# ❌ 錯誤：在 Command 中驗證
response = context.api_client.post(...)
assert response.status_code == 200  # 應該在 Then 中驗證
```

### R2: 參數名稱使用 snake_case

```python
# ✅ 正確：使用 snake_case
json={"lesson_id": 1, "progress": 80}

# ❌ 錯誤：使用 camelCase
json={"lessonId": 1, "progress": 80}
```

### R3: 必須從 context.ids 取得 user_id

```python
# ✅ 正確：從 context.ids 取得
if user_name not in context.ids:
    raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
user_id = context.ids[user_name]
token = context.jwt_helper.generate_token(user_id)

# ❌ 錯誤：直接使用用戶名稱
token = context.jwt_helper.generate_token(user_name)
```

### R4: 必須產生 JWT Token（如果 API 需要認證）

```python
# ✅ 正確：產生 token 並放在 header
token = context.jwt_helper.generate_token(user_id)
response = context.api_client.post(
    "/api/v1/...",
    headers={"Authorization": f"Bearer {token}"},
    json={...}
)

# ❌ 錯誤：沒有 token
response = context.api_client.post("/api/v1/...", json={...})
```

### R5: 必須儲存 response 到 context.last_response

```python
# ✅ 正確：儲存 response
context.last_response = response

# ❌ 錯誤：沒有儲存
response = context.api_client.post(...)
# 沒有存入 context，Then 無法驗證
```

### R6: 使用 context.api_client

```python
# ✅ 正確：使用 context.api_client
response = context.api_client.post(...)

# ❌ 錯誤：自己創建 client
from fastapi.testclient import TestClient
client = TestClient(app)
response = client.post(...)
```

### R7: 檢查 user_id 是否存在

```python
# ✅ 正確：檢查是否存在
if user_name not in context.ids:
    raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先建立用戶")
user_id = context.ids[user_name]
```

### R8: HTTP Method 選擇

```python
# POST：創建資源
response = context.api_client.post("/api/v1/orders", ...)

# PUT：完整更新資源
response = context.api_client.put(f"/api/v1/orders/{order_id}", ...)

# PATCH：部分更新資源
response = context.api_client.patch(f"/api/v1/orders/{order_id}", ...)

# DELETE：刪除資源
response = context.api_client.delete(f"/api/v1/orders/{order_id}", ...)
```

### R9: API Endpoint Path 必須嚴格遵循 api.yml

```yaml
# ${API_SPECS_DIR}/api.yml
paths:
  /courses/{courseId}/progress:
    post:
      summary: 更新課程 {courseId} 的影片進度為 {progress}%
```

對應的 Gherkin 語句：
```gherkin
When 用戶 "Alice" 更新課程 1 的影片進度為 80%
```

```python
# ✅ 正確：path 來自 api.yml（/courses/{courseId}/progress）
response = context.api_client.post(
    f"/api/v1/courses/{course_id}/progress",
    headers={"Authorization": f"Bearer {token}"},
    json=request_body
)

# ❌ 錯誤：自行發明的 path
response = context.api_client.post(
    "/api/v1/lesson-progress/update-video-progress",
    headers={"Authorization": f"Bearer {token}"},
    json=request_body
)
```

---

## 不需要認證的 API

```gherkin
Given 用戶 "Alice" 已註冊，email 為 "alice@test.com"
```

```python
from behave import given


@given('用戶 "{user_name}" 已註冊，email 為 "{email}"')
def step_impl(context, user_name, email):
    # 不需要 token
    response = context.api_client.post(
        "/api/v1/auth/register",
        json={
            "email": email,
            "password": "Password123",
            "name": user_name
        }
    )
    context.last_response = response

    # 從 response 提取 user_id 並存入 context.ids
    if response.status_code in [200, 201]:
        data = response.json()
        context.ids[user_name] = data.get("user", {}).get("id", user_name)
```

---

**適用框架**：Python + Behave + FastAPI TestClient
