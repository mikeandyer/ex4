# Python E2E Test 技術架構決策文件（Behave + FastAPI 版本）

## 文件目的

本文件記錄了 E2E 測試的技術選型決策、專案初始化方式和架構設計。
使用 **Behave** 作為 BDD 測試框架，搭配 **FastAPI** 作為後端框架。

> 📎 詳細的技術選型對比與決策說明，另見上層目錄的 **架構決策文件.md**。

---

## 專案初始化

### Python 專案建立標準步驟

FastAPI 沒有官方 CLI 建立工具，使用手動建立方式：

```bash
# 1. 建立專案根目錄
mkdir -p ${PROJECT_ROOT}
cd ${PROJECT_ROOT}

# 2. 建立 Python 虛擬環境
python3 -m venv venv
source venv/bin/activate

# 3. 建立 requirements.txt（核心依賴）
cat > requirements.txt << 'EOF'
fastapi>=0.100.0
uvicorn[standard]>=0.20.0
sqlalchemy>=2.0.0
alembic>=1.10.0
psycopg2-binary>=2.9.0
pyjwt>=2.6.0
python-dotenv>=1.0.0
EOF

# 4. 建立 requirements-dev.txt（測試依賴）
cat > requirements-dev.txt << 'EOF'
-r requirements.txt
behave>=1.2.6
testcontainers[postgresql]>=3.7.0
httpx>=0.24.0
EOF

# 5. 安裝依賴
pip install -r requirements-dev.txt

# 6. 初始化 Alembic
alembic init alembic
```

| 步驟 | 工具/指令 | 說明 |
|------|----------|------|
| 虛擬環境 | `python3 -m venv venv` | 隔離專案依賴 |
| 套件管理 | `requirements.txt` | 核心依賴 |
| 測試依賴 | `requirements-dev.txt` | 含 Behave + Testcontainers |
| Migration | `alembic init alembic` | 建立 Alembic 設定與目錄 |

**重要**：`alembic.ini`、`alembic/env.py` 由 `alembic init` 自動產生，不手動建立。

---

## 技術棧總覽

| 技術面向 | 選擇 | 替代方案（未選用） |
|---------|------|------------------|
| BDD 框架 | **Behave** | pytest-bdd, Robot Framework |
| HTTP Client | FastAPI TestClient | requests, httpx |
| 資料庫 | PostgreSQL (Testcontainers) | MySQL, SQLite |
| ORM | SQLAlchemy 2.0 | Django ORM, Peewee |
| Schema 管理 | Alembic | SQLAlchemy create_all() |
| 認證機制 | JwtHelper (簡化 class) | Adapter Pattern |
| 測試隔離 | Truncate tables | Transaction rollback |
| 變數傳遞 | Behave context | pytest fixtures |
| 後端運行 | TestClient (in-process) | Docker Container |

---

## 專案結構

> 完整的專案目錄結構，請參閱以下 SSOT 檔案：
> - **共用結構**：`prompts/shared/project-structure.core.md`
> - **FastAPI 特定結構**：`prompts/rules/tech-stacks/fastapi-python/project-structure.patterns.md`

---

## 詳細決策說明

### 1. BDD 框架：Behave（純 Behave）

**選擇理由**：
- 原生支援 Gherkin 語法
- 學習曲線較低（相比 pytest-bdd 混合模式）
- Step Definitions 結構清晰

**Behave 特點**：
- `environment.py` 管理測試生命週期
- `context` 物件在步驟間傳遞資料
- Step Definitions 使用 `@given`, `@when`, `@then` 裝飾器

---

### 2. 資料庫：PostgreSQL (Testcontainers)

**選擇理由**：
- 與生產環境一致
- Testcontainers 自動管理容器生命週期
- 支援完整 SQL 特性

---

### 3. HTTP Client：FastAPI TestClient

**選擇理由**：
- 在測試進程中運行 ASGI app，無需真實 HTTP server
- 無需 Docker build，測試速度大幅提升
- API 與 requests 高度相似

---

### 4. Context 狀態管理

```python
def before_scenario(context, scenario):
    context.last_error = None        # Exception 捕獲
    context.last_response = None     # HTTP Response
    context.query_result = None      # Query 結果
    context.ids = {}                 # 名稱 → ID 映射
    context.memo = {}                # 其他臨時狀態

    context.db_session = _SessionLocal()
    context.api_client = TestClient(app)
    context.jwt_helper = JwtHelper()
```

---

## 測試執行流程

### 1. 環境啟動（before_all）

```
Behave 啟動
  ↓
啟動 PostgreSQL Container (Testcontainers)
  ↓
創建 DB Engine
  ↓
執行 Alembic Migration
  ↓
創建 Session Factory
```

### 2. 測試執行（before_scenario / after_scenario）

```
Scenario 開始
  ↓
before_scenario:
  - 創建 DB Session
  - 創建 TestClient
  - 創建 JwtHelper
  - 初始化 context
  ↓
執行 Step Definitions
  ↓
after_scenario:
  - Truncate Tables
  - 關閉 Session
  - 清理 context
  ↓
Scenario 結束
```

### 3. 環境清理（after_all）

```
所有測試完成
  ↓
停止 PostgreSQL Container
  ↓
清理資源
```

---

## 測試指令

```bash
# 執行所有測試
behave ${ALL_FEATURES_DIR}/

# 執行特定 feature
behave ${FEATURE_DIR}/xxx.feature
```

---

## 文件資訊

- **適用框架**：Python + Alembic + SQLAlchemy + FastAPI + Testcontainers
- **建立日期**：2026-02-20
- **參考來源**：架構決策文件.md
