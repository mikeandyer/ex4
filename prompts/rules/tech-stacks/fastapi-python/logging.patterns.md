# 日誌實踐規範 — Python FastAPI Code Patterns

> 對應核心規範：`../../日誌實踐規範.core.md`

---

## 日誌框架

使用 Python 標準庫 `logging` 模組，在每個模組頂部宣告 logger。

```python
# ❌ 直接 print
def create_order(user_id, request):
    print(f"Creating order for user {user_id}")

# ✅ 使用 logging
import logging

logger = logging.getLogger(__name__)

def create_order(user_id, request):
    logger.info("Creating order for userId=%s, items=%d", user_id, len(request.items))
```

---

## 日誌等級範例

### ERROR

```python
logger.error("Unexpected error: %s", str(ex), exc_info=True)
```

### WARNING

```python
logger.warning("Expired JWT token for %s %s", method, path)
logger.warning("Access denied: userId=%s, journeyId=%s", user_id, journey_id)
logger.warning("Failed to parse plan_items for productId=%s: %s", product_id, str(e))
```

### INFO

```python
logger.info("Order created: orderNumber=%s, userId=%s, totalPrice=%s", order_number, user_id, total_price)
logger.info("Payment submitted: orderId=%s, amount=%s, method=%s", order_id, amount, method)
logger.info("Role granted: userId=%s, journeyId=%s, roleType=%s", user_id, journey_id, role_type)
```

### DEBUG

```python
logger.debug("Fetching order orderNumber=%s for userId=%s", order_number, user_id)
logger.debug("Product list fetched: statusFilter=%s, count=%d", status_filter, len(products))
```

---

## API 層（FastAPI Router）

```python
# app/api/orders.py
import logging
from fastapi import APIRouter, Depends, Request
from app.core.deps import get_current_user_id

logger = logging.getLogger(__name__)
router = APIRouter()

@router.post("/api/v1/orders")
def create_order(request: CreateOrderRequest, current_user_id: int = Depends(get_current_user_id)):
    logger.info("Creating order for userId=%s, items=%d", current_user_id, len(request.items))
    return order_service.create_order(current_user_id, request)
```

---

## Service 層

```python
# app/services/order_service.py
import logging

logger = logging.getLogger(__name__)

class OrderService:
    def create_order(self, user_id: int, request):
        logger.debug("Creating order for userId=%s", user_id)

        # ... 業務邏輯 ...

        order = self.order_repo.save(order)
        logger.info("Order created: orderNumber=%s, userId=%s, totalPrice=%s, items=%d",
                     order.order_number, user_id, total_price, len(items))

        return response
```

---

## Security 層（Middleware / Dependency）

```python
# app/core/deps.py
import logging

logger = logging.getLogger(__name__)

def get_current_user_id(request: Request) -> int:
    logger.info(">>> %s %s", request.method, request.url.path)

    token = request.headers.get("Authorization", "")
    if not token.startswith("Bearer "):
        logger.debug("No Bearer token for %s %s", request.method, request.url.path)
        raise HTTPException(status_code=401, detail="未提供 Token")

    try:
        payload = jwt.decode(token[7:], SECRET_KEY, algorithms=[ALGORITHM])
        user_id = payload.get("sub")
        logger.debug("Authenticated userId=%s for %s %s", user_id, request.method, request.url.path)
        return int(user_id)
    except jwt.ExpiredSignatureError:
        logger.warning("Expired JWT token for %s %s", request.method, request.url.path)
        raise HTTPException(status_code=401, detail="Token 已過期")
    except jwt.InvalidTokenError as e:
        logger.warning("Invalid JWT token for %s %s: %s", request.method, request.url.path, str(e))
        raise HTTPException(status_code=401, detail="無效的 Token")
```

---

## 全域例外處理

```python
# app/core/exception_handlers.py
import logging
from fastapi import Request
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException

logger = logging.getLogger(__name__)

async def http_exception_handler(request: Request, exc: HTTPException):
    if exc.status_code >= 500:
        logger.error("Server error [%d]: %s", exc.status_code, exc.detail, exc_info=True)
    elif exc.status_code in (401, 403):
        logger.warning("Auth error [%d]: %s", exc.status_code, exc.detail)
    else:
        logger.info("Client error [%d]: %s", exc.status_code, exc.detail)
    return JSONResponse(status_code=exc.status_code, content={"message": exc.detail})

async def generic_exception_handler(request: Request, exc: Exception):
    logger.error("Unexpected error: %s", str(exc), exc_info=True)
    return JSONResponse(status_code=500, content={"message": "內部伺服器錯誤"})
```

---

## 日誌格式

```python
# ❌ 不易搜尋
logger.info(f"使用者 {user_id} 建立了訂單 {order_number}")

# ✅ 結構化 key=value（使用 % 格式化）
logger.info("Order created: orderNumber=%s, userId=%s, totalPrice=%s", order_number, user_id, total_price)
```

**原則**：
- 使用 `%s`、`%d` 佔位符（logging 延遲格式化），不要用 f-string
- 使用 `key=value` 格式記錄參數
- 在訊息前加上簡短的事件描述（如 `Order created:`、`Payment submitted:`）

---

## 日誌配置

在 FastAPI 應用啟動時配置日誌：

```python
# app/core/logging_config.py
import logging

def setup_logging():
    logging.basicConfig(
        level=logging.DEBUG,
        format="%(asctime)s [%(threadName)s] %(levelname)-5s %(name)s - %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
    )
    # 降低第三方庫的日誌等級
    logging.getLogger("uvicorn").setLevel(logging.INFO)
    logging.getLogger("sqlalchemy.engine").setLevel(logging.INFO)
```

若需要顯示 SQL 語句（開發除錯）：

```python
logging.getLogger("sqlalchemy.engine").setLevel(logging.DEBUG)
```

---

**適用框架**：Python 3.11+ + FastAPI + SQLAlchemy
