# 02 - Red Light Patterns (FastAPI + Python + Behave)

## __init__.py 一致性檢查指令

```bash
# 掃描實際檔案
find ${STEP_DEFINITIONS_DIR} -type f -name "*.py" ! -name "__init__.py"

# 掃描 __init__.py 的 import 語句
grep "from \." ${STEP_DEFINITIONS_DIR}/__init__.py
```

## API JSON 欄位命名

```python
# ✅ 正確：snake_case
json={"lesson_id": 1, "progress": 80}
assert data["user_id"] == "Alice"

# ❌ 錯誤：camelCase
json={"lessonId": 1, "progress": 80}
assert data["userId"] == "Alice"
```

## API 呼叫對齊 api.yml

```python
# ✅ 正確：對齊 api.yml
# api.yml 定義 POST /websites，error schema 為 {"success": false, "error": {"code": "...", "message": "..."}}
response = context.api_client.post(
    "/api/v1/websites",
    json={"name": website_name},
)
error_message = response.json().get("error", {}).get("message")

# ❌ 錯誤：endpoint 或 response 結構與 api.yml 不一致
response = context.api_client.post(
    "/api/v1/website/create",  # 路徑與 api.yml 不一致
    json={"name": website_name},
)
error_message = response.json().get("detail")  # 結構與 api.yml 不一致
```

## Complete Example

### Input（Step Definition 樣板）

```python
# ${STEP_DEFINITIONS_DIR}/aggregate_given/lesson_progress.py

from behave import given

@given('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%，狀態為 "{status}"')
def step_impl(context, user_name, lesson_id, progress, status):
    """
    TODO: [事件風暴部位: Aggregate - LessonProgress]
    TODO: 參考 Aggregate-Given-Handler.md 實作
    """
    pass
```

### Output 1（Step Definition 程式碼）

```python
# ${STEP_DEFINITIONS_DIR}/aggregate_given/lesson_progress.py

from behave import given
from app.models.lesson_progress import LessonProgress
from app.repositories.lesson_progress_repository import LessonProgressRepository


@given('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%，狀態為 "{status}"')
def step_impl(context, user_name, lesson_id, progress, status):
    # 從 context 取得 db_session
    db_session = context.db_session

    # 初始化 Repository
    repository = LessonProgressRepository(db_session)

    # 狀態映射（中文 → 英文 enum）
    status_mapping = {
        "進行中": "IN_PROGRESS",
        "已完成": "COMPLETED",
        "未開始": "NOT_STARTED",
    }
    db_status = status_mapping.get(status, status)

    # 創建 Aggregate（SQLAlchemy Model instance）
    # 檢查 user_name 是否已有 ID
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先在 Given 步驟中建立用戶")

    user_id = context.ids[user_name]

    progress_entity = LessonProgress(
        user_id=user_id,
        lesson_id=lesson_id,
        progress=progress,
        status=db_status
    )

    # 儲存到資料庫
    repository.save(progress_entity)
```

### Output 2（SQLAlchemy Model）

```python
# app/models/lesson_progress.py

from sqlalchemy import Column, Integer, String, ForeignKey
from app.models import Base


class LessonProgress(Base):
    """課程進度 Aggregate - SQLAlchemy ORM Model"""

    __tablename__ = 'lesson_progress'

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(String, nullable=False)
    lesson_id = Column(Integer, nullable=False)
    progress = Column(Integer, default=0, nullable=False)
    status = Column(String, nullable=False)

    def __repr__(self):
        return f"<LessonProgress(user_id={self.user_id}, lesson_id={self.lesson_id}, progress={self.progress}, status='{self.status}')>"
```

### Output 3（Repository）

```python
# app/repositories/lesson_progress_repository.py

from typing import Optional
from sqlalchemy.orm import Session
from app.models.lesson_progress import LessonProgress


class LessonProgressRepository:
    """課程進度 Repository - 使用 SQLAlchemy"""

    def __init__(self, session: Session):
        self.session = session

    def save(self, progress: LessonProgress) -> None:
        """保存課程進度到資料庫"""
        self.session.merge(progress)
        self.session.commit()

    def find_by_user_and_lesson(self, user_id: str, lesson_id: int) -> Optional[LessonProgress]:
        """查詢課程進度"""
        return self.session.query(LessonProgress).filter_by(
            user_id=user_id,
            lesson_id=lesson_id
        ).first()
```

## R1: Step Definition 程式碼必須完整

```python
# ✅ 正確：完整的測試邏輯
@when('用戶 "{user_name}" 更新課程 {lesson_id:d} 的影片進度為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    # 從 context 取得 user_id
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    user_id = context.ids[user_name]

    # 產生 JWT Token
    token = context.jwt_helper.generate_token(user_id)

    # 執行 HTTP 請求
    response = context.api_client.post(
        "/api/v1/lesson-progress/update-video-progress",
        headers={"Authorization": f"Bearer {token}"},
        json={"lesson_id": lesson_id, "progress": progress}
    )
    context.last_response = response

# ❌ 錯誤：測試邏輯不完整
@when('用戶 "{user_name}" 更新課程 {lesson_id:d} 的影片進度為 {progress:d}%')
def step_impl(context, user_name, lesson_id, progress):
    pass
```

## R2: 所有依賴從 context 取得

```python
# ✅ 正確：從 context 取得
@given('...')
def step_impl(context, ...):
    db_session = context.db_session
    api_client = context.api_client
    jwt_helper = context.jwt_helper

# ❌ 錯誤：使用 fixture 參數
@given('...')
def step_impl(context, ..., db_session):  # 錯誤！Behave 不支援
    pass
```

## R8: Context 用於跨步驟傳遞資料

```python
# ✅ 正確：使用 context 傳遞資料
# Given
context.ids[user_name] = user_id

# When
user_id = context.ids[user_name]
token = context.jwt_helper.generate_token(user_id)
response = context.api_client.post(...)
context.last_response = response

# Then
response = context.last_response
assert response.status_code == 200
```

## R9: 使用 snake_case

```python
# ✅ 正確：使用 snake_case
json={"lesson_id": 1, "progress": 80}

# ❌ 錯誤：使用 camelCase
json={"lessonId": 1, "progress": 80}
```

## 預期結果：測試執行會失敗（紅燈）

```bash
$ behave ${FEATURE_DIR}/01-增加影片進度.feature

Feature: 課程平台 - 增加影片進度
  Rule: 影片進度必須單調遞增
    Scenario: 成功增加影片進度
      Given 用戶 "Alice" 在課程 1 的進度為 70%，狀態為 "進行中"  # Passed
      When 用戶 "Alice" 更新課程 1 的影片進度為 80%              # Failed

Failing scenarios:
  ${FEATURE_DIR}/01-增加影片進度.feature:10  成功增加影片進度

AssertionError: assert 404 in [200, 201, 204]
```

**這就是紅燈**：
- Step Definition 程式碼完整且正確
- SQLAlchemy Model 定義完整
- Repository 定義完整並使用真實資料庫
- 測試基礎設施（environment.py）設定完成
- 後端 API 未實作（HTTP 404）
- 測試執行會失敗

## 移除 @ignore 後驗證

```bash
# 執行該 feature 的測試，確認達到紅燈狀態
behave ${FEATURE_DIR}/01-增加影片進度.feature

# 執行所有未標記 @ignore 的測試
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

## Testcontainers 設定

environment.py 必須使用 Testcontainers 啟動 PostgreSQL：

```python
# ${ALL_FEATURES_DIR}/environment.py
# before_all() 中使用 testcontainers 啟動 PostgreSQL
# before_scenario() 中初始化 context（db_session, api_client, jwt_helper）
# after_scenario() 中清理 db_session
# after_all() 中停止 testcontainers
```

---

**適用框架**：Python + Behave + FastAPI + SQLAlchemy + Testcontainers
