# 03 - Green Light Patterns (FastAPI + Python + Behave)

## Behave 測試指令

```bash
# 紅燈確認：執行所有非 @ignore 測試
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore

# 開發階段：執行特定 Feature 檔案（快速迭代）
behave ${FEATURE_DIR}/01-增加影片進度.feature

# 開發階段：執行特定 Scenario（最快）
behave ${FEATURE_DIR}/01-增加影片進度.feature --name "成功增加影片進度"

# 完成階段：執行所有已完成紅燈的測試（總回歸測試）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

**範例執行流程**：
```
開發階段（快速迭代）：
→ behave ${FEATURE_DIR}/01-增加影片進度.feature
  FAILED: HTTP 404 Not Found

→ 建立 API endpoint
→ behave ${FEATURE_DIR}/01-增加影片進度.feature
  FAILED: HTTP 500 Internal Server Error

→ 修正 Service 邏輯
→ behave ${FEATURE_DIR}/01-增加影片進度.feature
  FAILED: HTTP 400 Bad Request (進度不可倒退)

→ 調整業務規則驗證
→ behave ${FEATURE_DIR}/01-增加影片進度.feature
  PASSED ✅（特定測試通過）

完成驗證（回歸測試）：
→ behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
  2 features passed, 5 scenarios passed ✅（所有測試通過，真正完成！）
```

## DBML/ORM 對齊表

第一階段檢查時使用：

```
### Model: {model_name}
檔案：app/models/{file}.py（見 ${ARCHITECTURE_PATH}）

| DBML 欄位 | 型別 | 約束 | ORM 狀態 |
|-----------|------|------|----------|
| {field}   | {type} | {constraints} | ✅/❌ |
```

SQLAlchemy 型別對應：

| DBML 型別 | SQLAlchemy 型別 |
|-----------|----------------|
| integer | Integer |
| varchar | String |
| timestamp | DateTime |
| boolean | Boolean |
| text | Text |

## FastAPI Router 創建模式

### HTTP 404 修復 - 創建 API Endpoint

```python
# app/api/lesson_progress.py
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.core.deps import get_db

router = APIRouter()

@router.post("/lesson-progress/update-video-progress")
def update_video_progress(request: UpdateVideoProgressRequest, db: Session = Depends(get_db)):
    # TODO: 實作業務邏輯
    pass
```

### 註冊 Router

```python
# app/main.py
from app.api.lesson_progress import router as lesson_progress_router
app.include_router(lesson_progress_router, prefix="/api/v1")
```

## HTTP 錯誤處理模式

### HTTP 500 修復
```python
# 檢查錯誤訊息，修正 Service/Repository 邏輯
# 常見原因：SQLAlchemy query 錯誤、型別不匹配
```

### HTTP 400 修復
```python
# 確認業務規則正確實作
# 調整 Pydantic schema 驗證或 Service 驗證邏輯
```

## JWT / deps 模式

### HTTP 401 修復

```python
# app/core/deps.py
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer

security = HTTPBearer()

def get_current_user_id(credentials = Depends(security)):
    """驗證 JWT Token 並返回 user_id"""
    # 確認 JWT 密鑰與測試用的 JwtHelper 一致
    token = credentials.credentials
    # ... 驗證 token 並提取 user_id
    return user_id
```

## 最小增量開發範例

```python
# ❌ 做太多了（測試沒要求）
@router.post("/lesson-progress/update-video-progress")
def update_video_progress(request):
    validate_inventory()      # 沒測試
    send_email_notification() # 沒測試
    log_audit_trail()        # 沒測試
    return update_progress_logic(request)

# ✅ 剛好夠（只實作測試要求的）
@router.post("/lesson-progress/update-video-progress")
def update_video_progress(request):
    return update_progress_logic(request)
```

## api.yml x Step Definition 對齊檢查

第二階段檢查時使用：

```
### Endpoint: {METHOD} {path}

| 檢查項目 | api.yml | Step Definition | 狀態 |
|----------|---------|-----------------|------|
| Path     | {path}  | {path}          | ✅/❌ |
| Method   | {method}| {method}        | ✅/❌ |
| Request  | {schema}| {json}          | ✅/❌ |
| Response | {schema}| {access}        | ✅/❌ |

Error Messages 對齊：
| Scenario | api.yml status | api.yml message | Step expects | 狀態 |
|----------|---------------|-----------------|-------------|------|
| {name}   | {code}        | {message}       | {message}   | ✅/❌ |
```

---

**適用框架**：Python + Behave + FastAPI + SQLAlchemy + Testcontainers
