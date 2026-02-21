# Aggregate-Given-Handler Code Patterns (Python + Behave + SQLAlchemy)

## Pattern Examples (Python Behave)

### 單一 Aggregate

```gherkin
Given 用戶 "Alice" 的購物車中商品 "PROD-001" 的數量為 2
```

```python
from behave import given
from app.models.cart_item import CartItem
from app.repositories.cart_repository import CartRepository


@given('用戶 "{user_name}" 的購物車中商品 "{product_id}" 的數量為 {quantity:d}')
def step_impl(context, user_name, product_id, quantity):
    # 1. 從 context 取得 db_session
    db_session = context.db_session

    # 2. 初始化 Repository
    repository = CartRepository(db_session)

    # 3. 取得用戶 ID（應該在之前的 Given 中建立）
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先建立用戶")
    user_id = context.ids[user_name]

    # 4. 創建 Aggregate（SQLAlchemy Model instance）
    cart_item = CartItem(
        user_id=user_id,
        product_id=product_id,
        quantity=quantity
    )

    # 5. 儲存到資料庫
    repository.save(cart_item)
```

### 複合主鍵 Aggregate

```gherkin
Given 用戶 "Alice" 在課程 1 的進度為 70%，狀態為 "進行中"
```

```python
from behave import given
from app.models.lesson_progress import LessonProgress
from app.repositories.lesson_progress_repository import LessonProgressRepository


@given('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%，狀態為 "{status}"')
def step_impl(context, user_name, lesson_id, progress, status):
    # 從 context 取得 db_session
    db_session = context.db_session
    repository = LessonProgressRepository(db_session)

    # 狀態映射（中文 → 英文 enum）
    status_mapping = {
        "進行中": "IN_PROGRESS",
        "已完成": "COMPLETED",
        "未開始": "NOT_STARTED",
    }
    db_status = status_mapping.get(status, status)

    # 取得用戶 ID
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    # 創建 Aggregate
    progress_entity = LessonProgress(
        user_id=user_id,
        lesson_id=lesson_id,
        progress=progress,
        status=db_status
    )

    # 儲存到資料庫
    repository.save(progress_entity)
```

### 建立用戶（DataTable）

```gherkin
Given 系統中有以下用戶：
  | userId | name  | email           |
  | 1      | Alice | alice@test.com  |
  | 2      | Bob   | bob@test.com    |
```

```python
from behave import given
from app.models.user import User
from app.repositories.user_repository import UserRepository


@given('系統中有以下用戶：')
def step_impl(context):
    db_session = context.db_session
    repository = UserRepository(db_session)

    for row in context.table:
        user = User(
            id=int(row['userId']),
            name=row['name'],
            email=row['email']
        )
        repository.save(user)

        # 儲存 ID 到 context（用名稱作為 key）
        context.ids[row['name']] = user.id
```

---

## Repository Pattern with SQLAlchemy

### Repository 結構

```python
# app/repositories/cart_repository.py

from typing import Optional
from sqlalchemy.orm import Session
from app.models.cart_item import CartItem


class CartRepository:
    """購物車 Repository - 使用 SQLAlchemy"""

    def __init__(self, session: Session):
        self.session = session

    def save(self, cart_item: CartItem) -> None:
        """保存購物車項目到資料庫"""
        self.session.merge(cart_item)  # 使用 merge 處理 upsert
        self.session.commit()

    def find_by_user_and_product(
        self,
        user_id: str,
        product_id: str
    ) -> Optional[CartItem]:
        """根據用戶和商品查詢購物車項目"""
        return self.session.query(CartItem).filter_by(
            user_id=user_id,
            product_id=product_id
        ).first()
```

### SQLAlchemy Model 結構

```python
# app/models/cart_item.py

from sqlalchemy import Column, String, Integer
from app.models import Base


class CartItem(Base):
    """購物車項目 Aggregate - SQLAlchemy ORM Model"""

    __tablename__ = 'cart_items'

    # 複合主鍵
    user_id = Column(String, primary_key=True)
    product_id = Column(String, primary_key=True)

    # 屬性
    quantity = Column(Integer, nullable=False)

    def __init__(self, user_id: str, product_id: str, quantity: int):
        self.user_id = user_id
        self.product_id = product_id
        self.quantity = quantity
```

---

## Context ID Storage

### 範例

```python
# 儲存用戶 ID
context.ids["Alice"] = user.id
context.ids["Bob"] = user.id

# 取得用戶 ID
user_id = context.ids["Alice"]
```

### 使用時機

在 Command-Handler 和 Query-Handler 中取用：

```python
# Command-Handler 中使用
user_id = context.ids["Alice"]
token = context.jwt_helper.generate_token(user_id)
response = context.api_client.post(...)
```

---

## Critical Rules - Code Examples

### R2: 使用 SQLAlchemy ORM

```python
# ✅ 正確：使用 SQLAlchemy Model
cart_item = CartItem(user_id="Alice", product_id="PROD-001", quantity=2)

# ❌ 錯誤：使用字典
cart_item = {"user_id": "Alice", "product_id": "PROD-001", "quantity": 2}
```

### R3: 使用 Repository Pattern

```python
# ✅ 正確：使用 Repository
repository = CartRepository(context.db_session)
repository.save(cart_item)

# ❌ 錯誤：直接使用 Session
context.db_session.add(cart_item)
context.db_session.commit()
```

### R4: 中文狀態映射到英文 enum

```python
# ✅ status="IN_PROGRESS"
# ❌ status="進行中"
```

### R5: 提供完整的複合 Key

```python
# ✅ CartItem(user_id="Alice", product_id="PROD-001", ...)
# ❌ CartItem(product_id="PROD-001", ...)
```

### R6: 儲存 ID 到 context.ids

```python
# ✅ 正確：儲存到 context.ids
context.ids["Alice"] = user.id

# ❌ 錯誤：沒有儲存
repository.save(user)
```

### R7: 從 context.db_session 取得 Session

```python
# ✅ 正確：從 context 取得
db_session = context.db_session
repository = LessonProgressRepository(db_session)

# ❌ 錯誤：自己創建 session
repository = LessonProgressRepository(Session())
```

### R8: 使用 merge 而非 add

```python
# ✅ 正確：使用 merge
def save(self, entity):
    self.session.merge(entity)
    self.session.commit()

# ❌ 錯誤：使用 add（可能重複插入失敗）
def save(self, entity):
    self.session.add(entity)
    self.session.commit()
```

### R9: 檢查依賴的 ID 是否存在

```python
# ✅ 正確：檢查依賴是否存在
if user_name not in context.ids:
    raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先建立用戶")
user_id = context.ids[user_name]
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
