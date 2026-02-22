# Python + Behave + FastAPI 慣例

## Step Definition 語法

```python
from behave import given, when, then

@given('某個前置條件 "{param}"')
def step_impl(context, param):
    pass

@when('執行某個操作')
def step_impl(context):
    pass

@then('驗證某個結果')
def step_impl(context):
    pass
```

## Context 物件

| 屬性 | 說明 |
|------|------|
| `context.api_client` | FastAPI TestClient 實例 |
| `context.jwt_helper` | JWT Token 產生器 |
| `context.db_session` | SQLAlchemy DB Session |
| `context.ids` | 儲存動態產生的 ID（dict） |
| `context.last_response` | 最近一次 HTTP response |

## HTTP Client

使用 FastAPI TestClient（透過 `context.api_client`）：

```python
# POST
context.last_response = context.api_client.post(
    "/api/resource",
    json={"field_name": value},
    headers={"Authorization": f"Bearer {token}"}
)

# GET
context.last_response = context.api_client.get(
    f"/api/resource/{resource_id}",
    headers={"Authorization": f"Bearer {token}"}
)

# PUT / PATCH / DELETE
context.last_response = context.api_client.put(...)
context.last_response = context.api_client.patch(...)
context.last_response = context.api_client.delete(...)
```

## Request Body

使用 snake_case JSON 欄位名稱（Python 慣例）：

```python
json={"user_name": "Alice", "total_amount": 1000}
```

## JWT

```python
token = context.jwt_helper.generate_token(user_id)
headers = {"Authorization": f"Bearer {token}"}
```

## 參數型別

| Behave 語法 | 型別 | 範例 |
|-------------|------|------|
| `{param:d}` | integer | `{count:d}` → `80` |
| `{param:f}` | float | `{rate:f}` → `0.5` |
| `"{param}"` | string | `"{name}"` → `"Alice"` |

## DataTable 與 DocString

```python
# DataTable
for row in context.table:
    value = row["欄位名稱"]

# DocString
text = context.text
```

## 測試執行

```bash
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

## ORM

使用 SQLAlchemy 操作資料庫：

```python
session = context.db_session
entity = session.query(Model).filter_by(id=entity_id).first()
```

## Module System

使用 `__init__.py` 進行明確的 imports：

```
app/
├── __init__.py
├── models/
│   ├── __init__.py
│   └── user.py
└── services/
    ├── __init__.py
    └── user_service.py
```

---

**適用框架**：Python + Behave + FastAPI TestClient
