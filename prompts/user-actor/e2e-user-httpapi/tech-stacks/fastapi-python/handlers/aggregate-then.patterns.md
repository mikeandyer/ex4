# Aggregate-Then-Handler Code Patterns (Python + Behave + SQLAlchemy)

## Pattern Examples (Python Behave)

### 驗證單一 Aggregate

```gherkin
And 用戶 "Alice" 的購物車中商品 "PROD-001" 的數量應為 2
```

```python
from behave import then
from app.repositories.cart_repository import CartRepository


@then('用戶 "{user_name}" 的購物車中商品 "{product_id}" 的數量應為 {quantity:d}')
def step_impl(context, user_name, product_id, quantity):
    # 從 context 取得 db_session
    db_session = context.db_session
    repository = CartRepository(db_session)

    # 取得用戶 ID
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    # 使用 Repository 查詢 Aggregate
    cart_item = repository.find_by_user_and_product(
        user_id=user_id,
        product_id=product_id
    )

    # Assert 屬性值
    assert cart_item is not None, f"找不到購物車項目"
    assert cart_item.quantity == quantity, f"預期數量 {quantity}，實際 {cart_item.quantity}"
```

### 驗證多個屬性

```gherkin
And 用戶 "Alice" 在課程 1 的進度應為 80%，狀態應為 "進行中"
```

```python
from behave import then
from app.repositories.lesson_progress_repository import LessonProgressRepository


@then('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度應為 {progress:d}%，狀態應為 "{status}"')
def step_impl(context, user_name, lesson_id, progress, status):
    db_session = context.db_session
    repository = LessonProgressRepository(db_session)

    # 狀態映射（中文 → 英文 enum）
    status_mapping = {
        "進行中": "IN_PROGRESS",
        "已完成": "COMPLETED",
        "未開始": "NOT_STARTED",
    }
    expected_status = status_mapping.get(status, status)

    # 取得用戶 ID
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    # 查詢 Aggregate
    progress_entity = repository.find_by_user_and_lesson(
        user_id=user_id,
        lesson_id=lesson_id
    )

    # Assert 多個屬性
    assert progress_entity is not None, f"找不到課程進度"
    assert progress_entity.progress == progress, f"預期進度 {progress}%，實際 {progress_entity.progress}%"
    assert progress_entity.status == expected_status, f"預期狀態 {expected_status}，實際 {progress_entity.status}"
```

### 驗證 Aggregate 存在

```gherkin
And 訂單 "ORDER-123" 應存在
```

```python
from behave import then
from app.repositories.order_repository import OrderRepository


@then('訂單 "{order_id}" 應存在')
def step_impl(context, order_id):
    db_session = context.db_session
    repository = OrderRepository(db_session)

    order = repository.find_by_id(order_id=order_id)
    assert order is not None, f"訂單 {order_id} 應該存在但找不到"
```

### 驗證 Aggregate 不存在

```gherkin
And 購物車中應不存在商品 "PROD-001"
```

```python
from behave import then
from app.repositories.cart_repository import CartRepository


@then('購物車中應不存在商品 "{product_id}"')
def step_impl(context, product_id):
    db_session = context.db_session
    repository = CartRepository(db_session)

    cart_item = repository.find_by_product(product_id=product_id)
    assert cart_item is None, f"商品 {product_id} 不應該存在但找到了"
```

### 驗證進度（常見情境）

```gherkin
And 用戶 "Alice" 在課程 1 的進度應為 80%
```

```python
from behave import then
from app.repositories.lesson_progress_repository import LessonProgressRepository


@then('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度應為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    db_session = context.db_session
    repository = LessonProgressRepository(db_session)

    # 取得用戶 ID
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    # 查詢並驗證
    progress_entity = repository.find_by_user_and_lesson(
        user_id=user_id,
        lesson_id=lesson_id
    )
    assert progress_entity is not None, f"找不到課程進度"
    assert progress_entity.progress == progress, f"預期進度 {progress}%，實際 {progress_entity.progress}%"
```

---

## Query Strategy - Code Examples

### 複合主鍵查詢

```gherkin
And 用戶 "Alice" 的購物車中商品 "PROD-001" 的數量應為 2
```

查詢方法：
```python
repository.find_by_user_and_product(user_id=user_id, product_id="PROD-001")
```

### 單一主鍵查詢

```gherkin
And 訂單 "ORDER-123" 的狀態應為 "已付款"
```

查詢方法：
```python
repository.find_by_id(order_id="ORDER-123")
```

---

## Repository 實作範例

```python
# app/repositories/lesson_progress_repository.py

from typing import Optional, List
from sqlalchemy.orm import Session
from app.models.lesson_progress import LessonProgress


class LessonProgressRepository:
    """課程進度 Repository"""

    def __init__(self, session: Session):
        self.session = session

    def save(self, progress: LessonProgress) -> None:
        """保存課程進度"""
        self.session.merge(progress)
        self.session.commit()

    def find_by_user_and_lesson(
        self,
        user_id: str,
        lesson_id: int
    ) -> Optional[LessonProgress]:
        """根據用戶和課程查詢進度"""
        return self.session.query(LessonProgress).filter_by(
            user_id=user_id,
            lesson_id=lesson_id
        ).first()

    def find_all_by_user(self, user_id: str) -> List[LessonProgress]:
        """查詢用戶的所有課程進度"""
        return self.session.query(LessonProgress).filter_by(
            user_id=user_id
        ).all()
```

---

## State Mapping - Code Example

```python
# ✅ 正確：使用英文 enum
assert progress_entity.status == "IN_PROGRESS"

# ❌ 錯誤：使用中文
assert progress_entity.status == "進行中"
```

---

## Critical Rules - Code Examples

### R1: 使用 Repository 查詢

```python
# ✅ 正確：使用 Repository
progress_entity = repository.find_by_user_and_lesson(
    user_id=user_id,
    lesson_id=lesson_id
)

# ❌ 錯誤：直接使用 Session
progress_entity = context.db_session.query(LessonProgress).filter_by(...).first()
```

### R2: 只驗證 Gherkin 提到的欄位

```python
# Gherkin: And 用戶 "Alice" 在課程 1 的進度應為 80%

# ✅ 正確：只驗證 progress
assert progress_entity.progress == 80

# ❌ 錯誤：驗證額外的欄位
assert progress_entity.progress == 80
assert progress_entity.updated_at is not None  # Gherkin 沒提到
```

### R3: 中文狀態映射到英文 enum

```python
# ✅ assert progress_entity.status == "IN_PROGRESS"
# ❌ assert progress_entity.status == "進行中"
```

### R4: 使用完整的查詢條件

```python
# Gherkin: And 用戶 "Alice" 在課程 1 的進度應為 80%

# ✅ 正確：使用完整的查詢條件
repository.find_by_user_and_lesson(user_id=user_id, lesson_id=1)

# ❌ 錯誤：缺少查詢條件
repository.find_by_lesson(lesson_id=1)  # 沒有指定用戶
```

### R5: 驗證 Aggregate 存在性

```python
# Gherkin: And 訂單 "ORDER-123" 應存在

# ✅ 正確：檢查不為 None
order = repository.find_by_id(order_id="ORDER-123")
assert order is not None, "訂單應該存在"

# ❌ 錯誤：沒有檢查存在性，直接訪問屬性可能報錯
order = repository.find_by_id(order_id="ORDER-123")
assert order.status == "PAID"  # 如果 order 是 None 會報錯
```

### R6: 從 context.db_session 取得 Session

```python
# ✅ 正確：從 context 取得
db_session = context.db_session
repository = LessonProgressRepository(db_session)

# ❌ 錯誤：自己創建 session
repository = LessonProgressRepository(Session())
```

### R7: 從 context.ids 取得用戶 ID

```python
# ✅ 正確：從 context.ids 取得
if user_name not in context.ids:
    raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
user_id = context.ids[user_name]

# ❌ 錯誤：直接使用用戶名稱
user_id = user_name  # 可能不是真正的 ID
```

### R8: 從資料庫查詢，不使用 API response

```python
# ✅ 正確：從資料庫查詢
progress_entity = repository.find_by_user_and_lesson(user_id=user_id, lesson_id=1)
assert progress_entity.progress == 80

# ❌ 錯誤：使用 API response
response = context.last_response
data = response.json()
assert data["progress"] == 80  # 這是 ReadModel-Then-Handler 的工作
```

### R9: Assert 訊息要清晰

```python
# ✅ 正確：清晰的訊息
assert progress_entity.progress == progress, f"預期進度 {progress}%，實際 {progress_entity.progress}%"

# ❌ 錯誤：沒有訊息
assert progress_entity.progress == progress
```

---

## 驗證列表（List）

```gherkin
And 用戶 "Alice" 應有 2 個課程進度記錄
```

```python
@then('用戶 "{user_name}" 應有 {count:d} 個課程進度記錄')
def step_impl(context, user_name, count):
    db_session = context.db_session
    repository = LessonProgressRepository(db_session)

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    progress_list = repository.find_all_by_user(user_id=user_id)
    assert len(progress_list) == count, f"預期 {count} 個記錄，實際 {len(progress_list)} 個"
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
