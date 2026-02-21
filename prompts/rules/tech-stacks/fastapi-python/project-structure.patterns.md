# 專案結構 — FastAPI Python Patterns

> 對應核心結構：`../../../shared/project-structure.core.md`

---

## 應用程式碼結構

```
app/
├── api/                        # FastAPI endpoints
├── core/                       # config, deps
├── models/                     # SQLAlchemy ORM Models
│   └── __init__.py             # Base 定義
├── repositories/               # Repository 實作
├── services/                   # Business Logic
├── ports/                      # （選用）Port interfaces + co-located Adapters
│   └── <capability>/           # 例如 stripe/, dns/, docker/
│       ├── <name>_port.py              # Port 介面（ABC）
│       ├── real_<name>.py              # Production adapter
│       └── fake_<name>.py              # Test adapter（fake）
└── main.py                     # FastAPI app

alembic/
├── env.py                      # 由 alembic init 產生
└── versions/                   # Migration 檔案
```

---

## 測試 Support 結構

```
specs/features/
├── environment.py              # Behave hooks（初始化 context、Testcontainers、DB）
├── steps/                      # Step Definitions（目錄分類 + 一個 step 一個 module）
│   ├── aggregate_given/
│   ├── commands/
│   ├── query/
│   ├── aggregate_then/
│   ├── readmodel_then/
│   └── common_then/
└── helpers/                    # JWT Helper 等
```

---

## 根目錄設定檔

```
requirements.txt                # 核心依賴
requirements-dev.txt            # 測試依賴
alembic.ini                     # 由 alembic init 產生
docker-compose.yml              # 開發用 PostgreSQL
```

---

**適用框架**：Python + Alembic + SQLAlchemy + FastAPI + Testcontainers
