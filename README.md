# WSA 課程平台 - Python 版本

## 技術棧

- **Python**: 3.11+
- **Web Framework**: FastAPI
- **ORM**: SQLAlchemy 2.0
- **Database**: PostgreSQL 15 (via Testcontainers)
- **BDD Testing**: Behave
- **Migration**: Alembic

## 目錄結構

```
├── app/                        # 應用程式主程式碼
│   ├── api/                    # FastAPI endpoints
│   ├── models/                 # SQLAlchemy models
│   ├── repositories/           # Data access layer
│   ├── services/               # Business logic
│   ├── schemas/                # Pydantic schemas
│   ├── core/                   # Configuration & dependencies
│   └── main.py                 # FastAPI app entry
├── specs/                      # 規格產出物（SSOT）
│   ├── erm.dbml                # Database schema（SSOT）
│   ├── api.yml                 # API 規範（SSOT）
│   └── features/               # Behave BDD tests
│       ├── *.feature           # Feature files
│       ├── steps/              # Step definitions
│       ├── helpers/            # Test helpers (JWT, Fakes)
│       └── environment.py      # Test setup (Testcontainers + DB)
├── alembic/                    # Database migrations
├── prompts/                    # AI prompts for development
│   ├── e2e-user-httpapi/       # E2E User HTTP API testing prompts
│   │   ├── arguments.yml       # 路徑參數設定
│   │   ├── handlers/           # Handler patterns
│   │   └── *.md                # Workflow prompts (00-04)
│   ├── system-uml/             # System actor prompts
│   ├── rules/                  # Development rules
│   └── ut/                     # Unit test prompts
└── requirements.txt            # Python dependencies
```

## 快速開始

### 前置條件

- Python 3.11+
- Docker (for Testcontainers)

### 安裝依賴

```bash
pip install -r requirements.txt
```

### 執行測試

```bash
behave specs/features/
```

### 執行特定 Feature

```bash
behave specs/features/websites-create-website.feature
```

## E2E 開發流程

使用 `prompts/e2e-user-httpapi/` 中的 prompts 進行 BDD 開發：

1. **00-Database-Migration-Analysis.md** - 分析 Feature 需要的資料結構
2. **01-Feature-to-Step-Definition-Template.md** - 產生 Step Definition 樣板
3. **02-Red-Light.md** - 執行測試確認紅燈
4. **03-Green-Light.md** - 實作程式碼讓測試通過
5. **04-Refactoring.md** - 重構程式碼
