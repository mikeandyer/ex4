# ReadModel-Then-Handler Patterns (fastapi-python)

## 驗證單一記錄

```python
from behave import then


@then('查詢結果應包含進度 {progress:d}，狀態為 "{status}"')
def step_impl(context, progress, status):
    # 從 context.last_response 取得 response
    response = context.last_response
    data = response.json()

    # 狀態映射（中文 → 英文 enum）
    status_mapping = {
        "進行中": "IN_PROGRESS",
        "已完成": "COMPLETED",
        "未開始": "NOT_STARTED",
    }
    expected_status = status_mapping.get(status, status)

    # 驗證欄位
    assert data["progress"] == progress, f"預期進度 {progress}，實際 {data['progress']}"
    assert data["status"] == expected_status, f"預期狀態 {expected_status}，實際 {data['status']}"
```

---

## 驗證列表

```python
from behave import then


@then('查詢結果應包含 {count:d} 個商品')
def step_impl(context, count):
    response = context.last_response
    data = response.json()

    items = data.get("items", [])
    assert len(items) == count, f"預期 {count} 個商品，實際 {len(items)} 個"


@then('第一個商品的 ID 應為 "{product_id}"，數量為 {quantity:d}')
def step_impl(context, product_id, quantity):
    response = context.last_response
    data = response.json()

    items = data.get("items", [])
    assert len(items) > 0, "商品列表為空"

    first_item = items[0]
    assert first_item["product_id"] == product_id, f"預期 {product_id}，實際 {first_item['product_id']}"
    assert first_item["quantity"] == quantity, f"預期數量 {quantity}，實際 {first_item['quantity']}"
```

---

## 驗證嵌套結構

```python
from behave import then


@then('查詢結果應包含用戶名稱為 "{user_name}"')
def step_impl(context, user_name):
    response = context.last_response
    data = response.json()

    assert data["user_name"] == user_name, f"預期 {user_name}，實際 {data['user_name']}"


@then('查詢結果應包含訂單狀態為 "{status}"')
def step_impl(context, status):
    response = context.last_response
    data = response.json()

    # 狀態映射（中文 → 英文 enum）
    status_mapping = {
        "已付款": "PAID",
        "待付款": "PENDING",
        "已取消": "CANCELLED",
        "已完成": "COMPLETED",
    }
    expected_status = status_mapping.get(status, status)

    assert data["status"] == expected_status, f"預期 {expected_status}，實際 {data['status']}"


@then('查詢結果應包含金額 {amount:d}')
def step_impl(context, amount):
    response = context.last_response
    data = response.json()

    assert data["total_amount"] == amount, f"預期 {amount}，實際 {data['total_amount']}"
```

---

## 驗證空結果

```python
from behave import then


@then('查詢結果應為空列表')
def step_impl(context):
    response = context.last_response
    data = response.json()

    items = data.get("items", [])
    assert len(items) == 0, f"預期空列表，實際有 {len(items)} 個項目"
```

---

## Nested Structure

### 驗證嵌套物件

```python
from behave import then


@then('查詢結果的配送資訊應包含地址為 "{address}"，收件人為 "{recipient}"')
def step_impl(context, address, recipient):
    response = context.last_response
    data = response.json()

    shipping = data.get("shipping", {})
    assert shipping["address"] == address, f"預期 {address}，實際 {shipping.get('address')}"
    assert shipping["recipient"] == recipient, f"預期 {recipient}，實際 {shipping.get('recipient')}"
```

### 驗證列表中的物件

```python
from behave import then


@then('第{index:d}個商品的 ID 為 "{product_id}"，數量為 {quantity:d}')
def step_impl(context, index, product_id, quantity):
    response = context.last_response
    data = response.json()

    items = data.get("items", [])
    # index 從 1 開始（第一個、第二個），轉換為 0-based
    actual_index = index - 1
    assert actual_index < len(items), f"沒有第 {index} 個商品"

    item = items[actual_index]
    assert item["product_id"] == product_id, f"預期 {product_id}，實際 {item['product_id']}"
    assert item["quantity"] == quantity, f"預期數量 {quantity}，實際 {item['quantity']}"
```

---

## Query Failure

```python
from behave import then


@then('錯誤訊息應為 "{message}"')
def step_impl(context, message):
    response = context.last_response
    data = response.json()

    actual_message = data.get("message") or data.get("detail") or data.get("error")
    assert actual_message == message, f"預期錯誤訊息 '{message}'，實際 '{actual_message}'"
```

---

## Critical Rules Code Examples

### R1: 使用 When 中的 response

```python
# ✅ 正確：使用 context.last_response
response = context.last_response
data = response.json()
assert data["progress"] == 80

# ❌ 錯誤：重新調用 API
response = context.api_client.get(...)  # 不應該重新調用
data = response.json()
```

### R2: 只驗證 Gherkin 提到的欄位

```python
# Gherkin: And 查詢結果應包含進度 80

# ✅ 正確：只驗證 progress
assert data["progress"] == 80

# ❌ 錯誤：驗證額外的欄位
assert data["progress"] == 80
assert data["created_at"] is not None  # Gherkin 沒提到
```

### R3: 欄位名稱使用 snake_case

```python
# ✅ 正確：使用 snake_case
assert data["user_name"] == "Alice"
assert data["total_amount"] == 1000

# ❌ 錯誤：使用 camelCase
assert data["userName"] == "Alice"
assert data["totalAmount"] == 1000
```

### R4: 列表索引注意

```python
# Gherkin: And 第一個商品的 ID 為 "PROD-001"

# ✅ 正確：第一筆是 items[0]
assert items[0]["product_id"] == "PROD-001"

# 或使用 1-based 到 0-based 轉換
index = 1  # 第一個
assert items[index - 1]["product_id"] == "PROD-001"
```

### R5: 驗證列表長度

```python
# ✅ 正確：先驗證長度
items = data.get("items", [])
assert len(items) == 2, f"預期 2 個商品，實際 {len(items)} 個"
assert items[0]["product_id"] == "PROD-001"

# ❌ 錯誤：沒有驗證長度（可能 IndexError）
items = data.get("items", [])
assert items[0]["product_id"] == "PROD-001"  # 如果 items 是空的會報錯
```

### R6: 可以合併多個 And 的驗證

```python
# 每個 step 都可以從 context.last_response 取得
@then('查詢結果應包含用戶名稱為 "{user_name}"')
def step_impl(context, user_name):
    data = context.last_response.json()
    assert data["user_name"] == user_name


@then('查詢結果應包含訂單狀態為 "{status}"')
def step_impl(context, status):
    data = context.last_response.json()
    assert data["status"] == status
```

### R7: 使用 response.json() 解析 JSON

```python
# ✅ 正確：使用 response.json()
data = response.json()
assert data["progress"] == 80

# ❌ 錯誤：使用其他方式
import json
data = json.loads(response.text)
```

### R8: 從 API response 驗證，不查詢資料庫

```python
# ✅ 正確：驗證 API response
response = context.last_response
data = response.json()
assert data["total_amount"] == 1000

# ❌ 錯誤：查詢資料庫
order = repository.find_by_id(...)  # 這是 Aggregate-Then-Handler 的工作
assert order.total_amount == 1000
```

### R9: Assert 訊息要清晰

```python
# ✅ 正確：清晰的訊息
assert data["progress"] == progress, f"預期進度 {progress}，實際 {data['progress']}"

# ❌ 錯誤：沒有訊息
assert data["progress"] == progress
```

---

## 驗證 DataTable

```python
from behave import then


@then('查詢結果應包含')
def step_impl(context):
    response = context.last_response
    data = response.json()

    # 狀態映射（中文 → 英文 enum）
    status_mapping = {
        "已付款": "PAID",
        "待付款": "PENDING",
        "已取消": "CANCELLED",
        "已完成": "COMPLETED",
    }

    for row in context.table:
        expected_status = status_mapping.get(row["狀態"], row["狀態"])
        assert data["user_name"] == row["用戶名稱"]
        assert data["order_id"] == row["訂單ID"]
        assert data["total_amount"] == int(row["金額"])
        assert data["status"] == expected_status
```

---

**文件建立日期**：2025-01-20
**文件版本**：E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + FastAPI TestClient
