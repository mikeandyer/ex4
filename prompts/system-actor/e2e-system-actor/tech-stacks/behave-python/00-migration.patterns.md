# 00 - Database Migration Analysis: Code Patterns

## Alembic 指令

```bash
# 檢查現有 migration 編號
ls alembic/versions/

# 執行自動生成 migration，指定遞增編號
alembic revision --autogenerate -m "{description}" --rev-id {next_number}

# 套用所有 migration
alembic upgrade head
```

**Migration 執行順序**：
```bash
# 1. 確保現有 migration 已套用
alembic upgrade head

# 2. 產生新的 migration
alembic revision --autogenerate -m "{description}" --rev-id {next_number}

# 3. 審查 Migration Script 後套用
alembic upgrade head
```

**`--rev-id` 參數**：必須手動指定遞增編號（如 `001`, `002`, `003`），確保編號有序而非 hash。

---

## Docker Compose PostgreSQL 啟動

```bash
# 啟動資料庫
docker-compose up -d

# 等待就緒後執行 Alembic
alembic upgrade head
```

---

## Testcontainers 資料庫設定

在 `environment.py` 的 `before_all()` 中使用 Testcontainers 啟動 PostgreSQL：

```python
# ${FEATURE_DIR}/environment.py

from testcontainers.postgres import PostgresContainer

def before_all(context):
    context.postgres = PostgresContainer("postgres:15")
    context.postgres.start()
    # ...設定連線字串...

    # 套用所有 migration
    from alembic.config import Config
    from alembic import command
    alembic_cfg = Config("alembic.ini")
    alembic_cfg.set_main_option("sqlalchemy.url", connection_url)
    command.upgrade(alembic_cfg, "head")
```

---

## ORM 型別映射表（DBML → SQLAlchemy）

| DBML 型別 | SQLAlchemy 型別 | 範例 |
|-----------|----------------|------|
| integer | Integer | `Column(Integer)` |
| varchar | String | `Column(String(255))` |
| text | Text | `Column(Text)` |
| timestamp | DateTime | `Column(DateTime)` |
| boolean | Boolean | `Column(Boolean)` |
| float | Float | `Column(Float)` |
| decimal | Numeric | `Column(Numeric(10, 2))` |
| uuid | String(36) 或 UUID | `Column(String(36))` |

---

## ORM 約束語法

| DBML 約束 | SQLAlchemy 語法 |
|-----------|----------------|
| not null | `nullable=False` |
| default | `default=` 或 `server_default=` |
| unique | `unique=True` 或 `UniqueConstraint(...)` |
| primary key | `primary_key=True` |
| ref: > table.column | `ForeignKey('table.column')` |
| indexes | `Index(...)` 或 `index=True` |

---

## ORM Model 目錄

所有 ORM Model 放在 `app/models/` 目錄：

```
app/models/
├── __init__.py
├── website.py
├── deployment.py
└── deployment_log.py
```

---

## Migration 檔案命名

- **存放位置**：`alembic/versions/`
- **檔名格式**：`{Revision ID}_{Description}.py`
- **範例**：`002_create_deployments_table.py`

---

## Behave 測試指令

```bash
# 執行所有測試
behave

# 執行特定 feature
behave ${FEATURE_DIR}/xxx.feature

# 排除 @ignore 標籤
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

---

## 決策模板（含 Alembic 指令）

```
【若為 GO】下一步行動：

1. 執行 Alembic Migration（如需要）
   ```bash
   alembic revision --autogenerate -m "{description}" --rev-id {next_number}
   alembic upgrade head
   ```

2. 進入測試階段
   → 01-Feature-to-Step-Definition-Template.md
```

---

## ORM Model 第二階段檢查範例

```
### Model: {model_name}
檔案：app/models/{file}.py

| DBML 欄位 | 型別 | 約束 | ORM 狀態 |
|-----------|------|------|----------|
| {field1} | {type} | {constraints} | ✅/❌ |
```

型別對照：
- integer → `Integer`
- varchar → `String`
- timestamp → `DateTime`
- not null → `nullable=False`
- default → `default=` 或 `server_default=`
- unique → `unique=True` 或 `UniqueConstraint`

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
