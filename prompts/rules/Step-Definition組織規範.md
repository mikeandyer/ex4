# Step Definition 組織規範

## 目的

確保 Behave Step Definition 檔案組織清晰、易於維護。

---

## 組織原則

- 一個 Step Pattern 對應一個 Python module
- 使用目錄分類（`aggregate_given/`, `commands/`, `query/` 等）
- 語意化檔名（避免 `steps.py` 這類大雜燴）

---

## 目錄結構範例

```
tests/features/steps/
├── __init__.py              # 匯入所有 step modules
├── aggregate_given/         # Given: 建立 Aggregate 狀態
│   ├── __init__.py
│   ├── lesson_progress.py
│   ├── user.py
│   └── journey.py
├── commands/                # When: 執行 Command
│   ├── __init__.py
│   ├── update_video_progress.py
│   └── subscribe_journey.py
├── query/                   # When: 執行 Query
│   ├── __init__.py
│   └── get_lesson_progress.py
├── aggregate_then/          # Then: 驗證 Aggregate 狀態
│   ├── __init__.py
│   └── lesson_progress.py
├── readmodel_then/          # Then: 驗證 ReadModel 結果
│   ├── __init__.py
│   └── progress_result.py
├── common_then/             # Then: 通用驗證（成功/失敗）
│   ├── __init__.py
│   ├── success.py
│   └── failure.py
└── helpers/                 # 共用輔助函式
    ├── __init__.py
    ├── status_mapping.py
    └── context_helpers.py
```

---

## __init__.py 匯入規範

`tests/features/steps/__init__.py` 必須匯入所有 step modules，否則 Behave 找不到 step definitions。

```python
# tests/features/steps/__init__.py

# Common Then
from .common_then import success
from .common_then import failure

# Aggregate Given
from .aggregate_given import user
from .aggregate_given import lesson_progress as given_lesson_progress

# Commands
from .commands import update_video_progress

# Aggregate Then
from .aggregate_then import lesson_progress as then_lesson_progress
```

**注意**：若 aggregate_given 和 aggregate_then 有同名模組，需使用別名避免衝突。

---

## 共用邏輯提取

### 狀態映射

```python
# tests/features/helpers/status_mapping.py

STATUS_MAPPING = {
    "進行中": "IN_PROGRESS",
    "已完成": "COMPLETED",
    "未開始": "NOT_STARTED",
}

def map_status(chinese_status: str) -> str:
    """將中文狀態映射為英文 enum"""
    return STATUS_MAPPING.get(chinese_status, chinese_status)
```

### Context 操作

```python
# tests/features/helpers/context_helpers.py

def get_user_id(context, user_name: str) -> str:
    """從 context 取得用戶 ID，若不存在則拋出錯誤"""
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")
    return context.ids[user_name]

def store_user_id(context, user_name: str, user_id: str) -> None:
    """儲存用戶 ID 到 context"""
    context.ids[user_name] = user_id
```

---

## 檢查清單

- [ ] 一個 Step Pattern 對應一個 Python module
- [ ] 使用目錄分類組織 step definitions
- [ ] `__init__.py` 已匯入所有 step modules
- [ ] 同名模組使用別名避免衝突
- [ ] 共用邏輯已提取到 `helpers/`
