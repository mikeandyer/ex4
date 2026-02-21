# Query-Handler Code Patterns (Python + Behave + FastAPI)

## 關鍵概念

### 1. 從 Context 取得 ID

```python
# 從 context.ids 取得用戶 ID
if user_name not in context.ids:
    raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
user_id = context.ids[user_name]
```

### 2. 產生 JWT Token

```python
# 使用 context.jwt_helper 產生 Token
token = context.jwt_helper.generate_token(user_id)
```

### 3. 構建 URL

**Path Parameters**：

```python
# 例如: /api/v1/lessons/{lesson_id}/progress
lesson_id = 1
url = f"/api/v1/lessons/{lesson_id}/progress"
```

**Query Parameters**：

```python
# 例如: /api/v1/journeys/{journey_id}/lessons?chapter_id={int}
journey_id = 1
chapter_id = 2
url = f"/api/v1/journeys/{journey_id}/lessons"
response = context.api_client.get(url, params={"chapter_id": chapter_id}, headers={...})
```

### 4. 執行 HTTP GET 請求

```python
response = context.api_client.get(
    url,
    headers={"Authorization": f"Bearer {token}"},
    params=params  # 如果有 query parameters
)
```

### 5. 儲存 response 到 context

```python
context.last_response = response
```

**重要**：不在 Query Handler 中驗證 response 內容，由 ReadModel-Then-Handler 處理

---

## Pattern Examples (Python Behave)

### Query 單一記錄

```gherkin
When 用戶 "Alice" 查詢課程 1 的進度
```

```python
from behave import when


@when('用戶 "{user_name}" 查詢課程 {lesson_id:d} 的進度')
def step_impl(context, user_name, lesson_id):
    # 1. 從 context.ids 取得 user_id
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    # 2. 產生 Token
    token = context.jwt_helper.generate_token(user_id)

    # 3. 構建 URL
    url = f"/api/v1/lessons/{lesson_id}/progress"

    # 4. 執行 HTTP GET 請求
    response = context.api_client.get(
        url,
        headers={"Authorization": f"Bearer {token}"}
    )

    # 5. 儲存結果
    context.last_response = response
```

### Query 列表（無 Query Parameters）

```gherkin
When 用戶 "Alice" 查詢購物車中的所有商品
```

```python
from behave import when


@when('用戶 "{user_name}" 查詢購物車中的所有商品')
def step_impl(context, user_name):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.get(
        "/api/v1/cart/items",
        headers={"Authorization": f"Bearer {token}"}
    )

    context.last_response = response
```

### Query 列表（有 Query Parameters）

```gherkin
When 用戶 "Alice" 查詢類別為 "電子產品" 的商品列表
```

```python
from behave import when


@when('用戶 "{user_name}" 查詢類別為 "{category}" 的商品列表')
def step_impl(context, user_name, category):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.get(
        "/api/v1/products",
        headers={"Authorization": f"Bearer {token}"},
        params={"category": category}
    )

    context.last_response = response
```

### Query 訂單詳情

```gherkin
When 用戶 "Alice" 查詢訂單 "ORDER-123" 的詳情
```

```python
from behave import when


@when('用戶 "{user_name}" 查詢訂單 "{order_id}" 的詳情')
def step_impl(context, user_name, order_id):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    token = context.jwt_helper.generate_token(user_id)

    response = context.api_client.get(
        f"/api/v1/orders/{order_id}",
        headers={"Authorization": f"Bearer {token}"}
    )

    context.last_response = response
```

---

## Critical Rules - Code Examples

### R1: Query 必須儲存 response 到 context.last_response

```python
# ✅ 正確：儲存 response
response = context.api_client.get(...)
context.last_response = response

# ❌ 錯誤：沒有儲存
response = context.api_client.get(...)
# 沒有存入 context，ReadModel-Then-Handler 無法驗證
```

### R2: 使用 HTTP GET method

```python
# ✅ 正確：使用 GET
response = context.api_client.get(url, ...)

# ❌ 錯誤：使用 POST
response = context.api_client.post(url, ...)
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
response = context.api_client.get(
    url,
    headers={"Authorization": f"Bearer {token}"}
)

# ❌ 錯誤：沒有 token
response = context.api_client.get(url)
```

### R5: 不在 Query Handler 中驗證 response 內容

```python
# ✅ 正確：不驗證內容
response = context.api_client.get(...)
context.last_response = response

# ❌ 錯誤：在 Query Handler 中驗證
response = context.api_client.get(...)
data = response.json()
assert data["progress"] == 80  # 應該在 ReadModel-Then-Handler 中驗證
```

### R6: Query Parameters 使用 params 參數

```python
# ✅ 正確：使用 params 參數
response = context.api_client.get(
    "/api/v1/journeys/1/lessons",
    params={"chapter_id": 2},
    headers={...}
)

# ❌ 錯誤：手動拼接 URL
response = context.api_client.get(
    "/api/v1/journeys/1/lessons?chapter_id=2",
    headers={...}
)
```

### R7: Path Parameters 使用 f-string

```python
# ✅ 正確：使用 f-string
lesson_id = 1
url = f"/api/v1/lessons/{lesson_id}/progress"

# ❌ 錯誤：使用字串拼接
url = "/api/v1/lessons/" + str(lesson_id) + "/progress"
```

### R8: 使用 context.api_client

```python
# ✅ 正確：使用 context.api_client
response = context.api_client.get(...)

# ❌ 錯誤：自己創建 client
from fastapi.testclient import TestClient
client = TestClient(app)
response = client.get(...)
```

---

## 不需要認證的 API

```gherkin
When 我呼叫健康檢查 API
```

```python
from behave import when


@when('我呼叫健康檢查 API')
def step_impl(context):
    # 不需要 token
    response = context.api_client.get("/api/v1/health")
    context.last_response = response
```

---

## Optional Query Parameters

```gherkin
# 範例 1: 沒有提到 category
When 用戶 "Alice" 查詢商品列表
```

```python
# 不傳遞 category
response = context.api_client.get("/api/v1/products", headers={...})
```

```gherkin
# 範例 2: 有提到 category
When 用戶 "Alice" 查詢類別為 "電子產品" 的商品列表
```

```python
# 傳遞 category
response = context.api_client.get(
    "/api/v1/products",
    params={"category": "電子產品"},
    headers={...}
)
```

---

**適用框架**：Python + Behave + FastAPI TestClient
