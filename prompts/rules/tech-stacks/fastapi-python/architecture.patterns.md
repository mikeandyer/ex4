# 程式架構規範 — Python FastAPI Code Patterns

> 對應核心規範：`../../程式架構規範.core.md`

---

## 檔案組織結構

### 應用程式程式碼目錄結構（範例）

```
app/
├── api/                    # API Endpoints / Controllers
│   ├── __init__.py
│   ├── orders.py          # 訂單相關的 API
│   └── products.py        # 商品相關的 API
├── services/               # Business Logic Services
│   ├── __init__.py
│   ├── order_service.py
│   └── inventory_service.py
├── repositories/           # Data Access Layer
│   ├── __init__.py
│   ├── order_repository.py
│   └── product_repository.py
├── models/                 # SQLAlchemy ORM Models
│   ├── __init__.py
│   ├── order.py
│   └── product.py
├── schemas/                # Request/Response Schemas (Pydantic)
│   ├── __init__.py
│   ├── order.py
│   └── product.py
├── core/                   # 核心工具和配置
│   ├── config.py
│   ├── deps.py            # 依賴注入
│   └── security.py        # 認證相關
└── main.py                # FastAPI app 入口
```

### Domain 程式碼放在 app/ 正下方

```python
# ✅ 所有業務相關的程式碼都放在 app/ 的對應目錄下
app/api/orders.py                        # 訂單 API
app/services/order_service.py           # 訂單業務邏輯
app/schemas/order.py                     # 訂單 schemas
app/models/order.py                      # 訂單 Model（紅燈階段已建立）
app/repositories/order_repository.py    # 訂單 Repository（紅燈階段已建立）
```

---

## Layer 1: Controller / API Endpoints

```python
# app/api/orders.py
from fastapi import APIRouter, Depends
from app.services.order_service import OrderService
from app.core.deps import get_current_user_id
from app.schemas.order import CreateOrderRequest

router = APIRouter()

@router.post("/api/orders")
def create_order(request: CreateOrderRequest, current_user_id: int = Depends(get_current_user_id)):
    # 解析 request
    product_id = request.product_id
    quantity = request.quantity

    # 呼叫 service（業務邏輯在這裡）
    service = OrderService()
    order = service.create_order(current_user_id, product_id, quantity)

    # 返回 response
    return {"order_id": order.id, "status": "created"}
```

---

## Layer 2: Service

```python
# app/services/order_service.py
from app.repositories.order_repository import OrderRepository
from app.repositories.product_repository import ProductRepository
from app.models.order import Order

class OrderService:
    def __init__(self, order_repo: OrderRepository, product_repo: ProductRepository):
        self.order_repo = order_repo
        self.product_repo = product_repo

    def create_order(self, user_id: int, product_id: int, quantity: int):
        # 業務規則：檢查商品是否存在
        product = self.product_repo.find_by_id(product_id)
        if not product:
            raise ProductNotFoundError()

        # 業務規則：檢查庫存是否足夠
        if product.stock < quantity:
            raise InsufficientStockError()

        # 業務邏輯：創建訂單
        order = Order(user_id=user_id, product_id=product_id, quantity=quantity)
        self.order_repo.save(order)

        # 業務邏輯：扣減庫存
        product.stock -= quantity
        self.product_repo.save(product)

        return order
```

---

## Layer 3: Repository

```python
# app/repositories/order_repository.py
from sqlalchemy.orm import Session
from app.models.order import Order

class OrderRepository:
    def __init__(self, session: Session):
        self.session = session

    def find_by_id(self, order_id: int):
        return self.session.query(Order).filter_by(id=order_id).first()

    def find_by_user(self, user_id: int):
        return self.session.query(Order).filter_by(user_id=user_id).all()

    def save(self, order: Order):
        self.session.merge(order)
        self.session.commit()
        return order
```

---

## 依賴注入範例

### 在生產環境

```python
# app/core/deps.py 或 app/main.py
from app.repositories.order_repository import OrderRepository
from app.repositories.product_repository import ProductRepository
from app.services.order_service import OrderService

# 使用真實的 PostgreSQL
order_repo = OrderRepository(production_db_session)
product_repo = ProductRepository(production_db_session)
service = OrderService(order_repo, product_repo)
```

### 在測試環境

```python
# tests/features/environment.py 或 step definitions 中
from app.repositories.order_repository import OrderRepository
from app.repositories.product_repository import ProductRepository
from app.services.order_service import OrderService

# E2E 測試也使用真實的 PostgreSQL（透過 Testcontainers）
order_repo = OrderRepository(test_db_session)
product_repo = ProductRepository(test_db_session)
service = OrderService(order_repo, product_repo)
```

---

## 檔案創建順序

```
步驟 1: 創建 schemas (如果需要)
→ app/schemas/order.py
→ 定義 Request/Response 的 Pydantic models

步驟 2: 創建 services
→ app/services/order_service.py
→ 實作業務邏輯

步驟 3: 創建 API endpoints
→ app/api/orders.py
→ 定義路由和 HTTP 處理

步驟 4: 在 main.py 中註冊路由
→ app/main.py
→ 將 API router 加入 FastAPI app
```

---

## 常見錯誤

### 業務邏輯寫在 Controller

```python
# ❌ 錯誤
@router.post("/api/orders")
def create_order(request):
    product = db.query(Product).filter_by(id=request.product_id).first()
    if product.stock < request.quantity:  # 業務邏輯不應在 Controller
        raise HTTPException(400, "庫存不足")
    # ...
```

```python
# ✅ 正確
@router.post("/api/orders")
def create_order(request):
    service = OrderService()
    return service.create_order(...)  # 業務邏輯在 Service
```

### Service 直接操作資料庫

```python
# ❌ 錯誤
class OrderService:
    def create_order(self):
        db.query(Order).filter_by(...)  # Service 不應直接操作資料庫
```

```python
# ✅ 正確
class OrderService:
    def __init__(self, repository):
        self.repository = repository

    def create_order(self):
        self.repository.find_by_id(...)  # 透過 Repository
```

### Domain 程式碼放在 walking_skeleton

```python
# ❌ 錯誤
app/walking_skeleton/api/orders.py
app/walking_skeleton/services/order_service.py
```

```python
# ✅ 正確
app/api/orders.py
app/services/order_service.py
```
