# 00 - Database Migration Patterns (FastAPI + Python)

## 專案初始化前置檢查

在執行任何 Alembic 指令之前，須先確認 FastAPI 專案已正確建立。

**檢查步驟**：

```
1. 檢查 ${PROJECT_ROOT}/ 目錄是否存在
2. 檢查 ${PROJECT_ROOT}/requirements.txt 是否存在
3. 檢查 ${PROJECT_ROOT}/app/main.py 是否存在
4. 檢查 ${PROJECT_ROOT}/alembic.ini 是否存在
5. 檢查 ${PROJECT_ROOT}/venv/ 是否存在（虛擬環境）
```

**若專案尚未建立** → 停止 Migration 分析，依照 `architecture-decision.md` 中的「專案初始化」章節建立 FastAPI 專案：

```bash
# 參照 architecture-decision.md 的標準步驟
mkdir -p ${PROJECT_ROOT}
cd ${PROJECT_ROOT}
python3 -m venv venv
source venv/bin/activate
pip install -r requirements-dev.txt
alembic init alembic
```

**若專案已存在但缺少依賴** → 執行安裝：

```bash
cd ${PROJECT_ROOT} && source venv/bin/activate && pip install -r requirements-dev.txt
```

> 📎 完整架構決策與技術選型，參見同目錄下的 **architecture-decision.md**。

---

## Alembic 指令

```bash
# 檢查現有 migration 編號
ls alembic/versions/

# 執行自動生成 migration，指定遞增編號
alembic revision --autogenerate -m "{description}" --rev-id {next_number}

# 套用 migration
alembic upgrade head
```

## Docker Compose 開發資料庫

開發階段使用的資料庫：
```
┌─────────────────────────────────────────────┐
│  docker-compose.yml 啟動的 PostgreSQL        │
│  - 名稱：chapter04-postgres                  │
│  - 埠號：5432（固定）                         │
│  - 資料庫：chapter04_dev                      │
│  - 特點：持久化、資料會保留                     │
│  - 啟動方式：docker compose up -d             │
└─────────────────────────────────────────────┘
```

資料庫啟動檢查（Alembic 指令前）：
```bash
# 步驟 1：啟動資料庫
docker-compose up -d

# 步驟 2：若 Docker Engine 未執行 → 停止執行，提示使用者
# 步驟 3：若專案無 docker-compose.yml → 停止執行，提示使用者
```

## Testcontainers 測試資料庫

測試階段使用的資料庫：
```
┌─────────────────────────────────────────────┐
│  testcontainers 自動建立的 PostgreSQL         │
│  - 名稱：隨機（如 tc-postgres-xyz）            │
│  - 埠號：隨機（如 54321）                      │
│  - 資料庫：test                               │
│  - 特點：暫時的、測試完就刪除、用完即丟          │
│  - 啟動方式：Behave 自動啟動，不需手動操作       │
└─────────────────────────────────────────────┘
```

## environment.py 測試初始化

```python
# ${ALL_FEATURES_DIR}/environment.py - before_all()

# 1. testcontainers 自動啟動一個「暫時的」PostgreSQL 容器
# 2. 設定 DATABASE_URL 環境變數（指向暫時容器）
# 3. 執行 alembic.command.upgrade(alembic_cfg, "head")
#    → 讀取 alembic/versions/ 裡所有的 migration 檔案
#    → 按照順序在暫時的測試容器中建立所有資料表
```

## ORM 型別對應表

| DBML 型別 | SQLAlchemy 型別 |
|-----------|----------------|
| integer | Integer |
| varchar | String |
| timestamp | DateTime |
| boolean | Boolean |
| text | Text |

## 約束語法對應

| DBML 約束 | SQLAlchemy 語法 |
|-----------|----------------|
| not null | `nullable=False` |
| default | `default=` 或 `server_default=` |
| unique | `unique=True` 或 `UniqueConstraint` |
| primary key | `primary_key=True` |
| ref: > | `ForeignKey()` |

## 索引語法對應

| DBML 索引 | SQLAlchemy 語法 |
|-----------|----------------|
| indexes | `Index()` 或 `index=True` |
| unique indexes | `unique=True` 或 `UniqueConstraint` |

## ORM Models 路徑

```
# 放置位置見 ${ARCHITECTURE_PATH}
app/models/            # SQLAlchemy ORM Models
app/models/__init__.py # Base 定義
```

## Migration 檔案路徑

```
alembic/versions/      # 所有 migration 檔案
```

## Migration 命名範例

```
alembic/versions/001_create_messages_table.py
alembic/versions/002_add_lesson_progress_tracking_schema.py
```

## Behave 測試執行

```bash
# 執行 BDD 測試
behave ${ALL_FEATURES_DIR}/
```

---

**適用框架**：Python + Alembic + SQLAlchemy + FastAPI + Testcontainers + Docker Compose
