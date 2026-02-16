# Chapter04 E2E + BDD 升級任務清單

## 概覽

- **功能名稱**: Chapter04 E2E + Behave BDD 升級
- **總任務數**: 32
- **預估並行機會**: 12 個任務可並行執行

---

## Phase 1: Setup（專案初始化）

> 目標：建立 E2E 測試所需的基礎目錄結構和配置檔案

- [x] T001 建立 E2E 測試目錄結構 `specs/features/`
- [x] T002 建立 E2E step definitions 目錄 `specs/features/steps/`
- [x] T003 建立 E2E helpers 目錄 `specs/features/helpers/`
- [x] T004 建立 app/core/ 核心模組目錄 `app/core/`
- [x] T005 建立 app/api/ API 路由目錄 `app/api/`
- [x] T006 初始化 Alembic 遷移環境 `alembic/`
- [x] T007 建立 docker-compose.yml 開發用 PostgreSQL `docker-compose.yml`

---

## Phase 2: Foundational（基礎建設）

> 目標：建立 E2E 測試的核心基礎設施，這些必須在任何 Feature 實作前完成

### 2.1 核心配置

- [x] T008 建立路徑管理與設定模組 `app/core/config.py`
- [x] T009 [P] 建立依賴注入模組 `app/core/deps.py`
- [x] T010 [P] 建立 app/core/__init__.py 導出模組 `app/core/__init__.py`

### 2.2 Alembic 配置

- [x] T011 配置 alembic.ini 連線設定 `alembic.ini`
- [x] T012 配置 alembic/env.py 自動載入 Models `alembic/env.py`

### 2.3 E2E 測試環境

- [x] T013 建立 JWT Helper 測試輔助工具 `specs/features/helpers/jwt_helper.py`
- [x] T014 建立 E2E environment.py（Testcontainers + PostgreSQL 整合）`specs/features/environment.py`
- [x] T015 [P] 建立 E2E steps/__init__.py 導入模組 `specs/features/steps/__init__.py`
- [x] T016 [P] 建立 E2E helpers/__init__.py 導入模組 `specs/features/helpers/__init__.py`

### 2.4 FastAPI 應用程式

- [x] T017 建立 FastAPI 主應用程式入口 `app/main.py`
- [x] T018 [P] 建立 app/api/__init__.py 路由註冊 `app/api/__init__.py`

---

## Phase 3: Prompts 撰寫（核心交付物）

> 目標：完成所有 E2E prompts，讓學員可以依循進行開發

### 3.1 主流程 Prompts

- [x] T019 撰寫 00-Database-Migration-Analysis.md（複製 Chapter03 並適配）`prompts/user-actor/e2e-user-httpapi/00-Database-Migration-Analysis.md`
- [x] T020 撰寫 01-Feature-to-Step-Definition-Template.md（從 pytest 轉為 Behave）`prompts/user-actor/e2e-user-httpapi/01-Feature-to-Step-Definition-Template.md`
- [x] T021 撰寫 02-Red-Light.md（HTTP 404 失敗 + Behave context）`prompts/user-actor/e2e-user-httpapi/02-Red-Light.md`
- [x] T022 撰寫 03-Green-Light.md（FastAPI endpoints 實作）`prompts/user-actor/e2e-user-httpapi/03-Green-Light.md`
- [x] T023 撰寫 04-Refactoring.md（複製 Chapter03 並適配）`prompts/user-actor/e2e-user-httpapi/04-Refactoring.md`
- [x] T024 [P] 撰寫架構決策文件.md `prompts/user-actor/e2e-user-httpapi/架構決策文件.md`

### 3.2 Handler Prompts

- [x] T025 [P] 撰寫 Aggregate-Given-Handler.md（SQLAlchemy 寫入 DB）`prompts/user-actor/e2e-user-httpapi/handlers/Aggregate-Given-Handler.md`
- [x] T026 [P] 撰寫 Aggregate-Then-Handler.md（SQLAlchemy 查詢 DB）`prompts/user-actor/e2e-user-httpapi/handlers/Aggregate-Then-Handler.md`
- [x] T027 [P] 撰寫 Command-Handler.md（HTTP POST/PUT/DELETE API）`prompts/user-actor/e2e-user-httpapi/handlers/Command-Handler.md`
- [x] T028 [P] 撰寫 Query-Handler.md（HTTP GET API）`prompts/user-actor/e2e-user-httpapi/handlers/Query-Handler.md`
- [x] T029 [P] 撰寫 ReadModel-Then-Handler.md（驗證 response.json()）`prompts/user-actor/e2e-user-httpapi/handlers/ReadModel-Then-Handler.md`
- [x] T030 [P] 撰寫 Success-Failure-Handler.md（驗證 HTTP status code）`prompts/user-actor/e2e-user-httpapi/handlers/Success-Failure-Handler.md`

---

## Phase 4: 範例 Feature 實作驗證

> 目標：選擇一個 Feature 完整走過 E2E 流程，驗證 prompts 可用性

- [x] T031 使用 01-增加影片進度.dsl.feature 執行完整 E2E 流程驗證 `specs/features/01-增加影片進度.feature`
- [x] T032 更新 README 說明如何執行 E2E 測試 `chapter04/README.md`

---

## 依賴關係圖

```
Phase 1 (Setup)
  T001-T007 ──┬──> Phase 2 (Foundational)
              │
Phase 2 (Foundational)
  T008 ───────┬──> T011, T012 (Alembic 配置)
  T009, T010 ─┤
  T013, T014 ─┼──> T017, T018 (FastAPI)
  T015, T016 ─┘
              │
              ├──> Phase 3 (Prompts)
              │
Phase 3 (Prompts)
  T019 ───────┬──> T020 ───> T021 ───> T022 ───> T023
              │    (主流程 Prompts 需依序撰寫)
  T024 ───────┤
  T025-T030 ──┘    (Handler Prompts 可並行)
              │
              └──> Phase 4 (驗證)
                   T031 ───> T032
```

---

## 並行執行機會

### Phase 2 可並行任務

```bash
# 可同時執行：
T009, T010, T015, T016, T018
```

### Phase 3 可並行任務

```bash
# Handler Prompts 可全部並行：
T025, T026, T027, T028, T029, T030

# 架構決策文件可與主流程並行：
T024
```

---

## 實作策略

### MVP 範圍（建議優先完成）

1. **Phase 1**: 全部（T001-T007）
2. **Phase 2**: 全部（T008-T018）
3. **Phase 3**:
   - T019（00-資料表分析）
   - T020（01-樣板）
   - T021（02-紅燈）
   - T022（03-綠燈）
   - T027（Command-Handler）
   - T030（Success-Failure-Handler）
4. **Phase 4**: T031（驗證）

### 增量交付

| 里程碑 | 任務範圍 | 可驗證成果 |
|--------|---------|-----------|
| M1: 基礎設施就緒 | T001-T018 | 可啟動 PostgreSQL 容器 + 執行空 Behave |
| M2: 主流程 Prompts | T019-T023 | 完整的開發流程文件 |
| M3: Handler Prompts | T025-T030 | 完整的程式碼生成指引 |
| M4: 驗證完成 | T031-T032 | 可執行的範例 E2E 測試 |

---

## 任務統計

| Phase | 任務數 | 可並行 |
|-------|--------|--------|
| Phase 1: Setup | 7 | 0 |
| Phase 2: Foundational | 11 | 5 |
| Phase 3: Prompts | 12 | 7 |
| Phase 4: 驗證 | 2 | 0 |
| **總計** | **32** | **12** |

---

## 文件版本

- **建立日期**：2025-01-20
- **版本**：1.2
- **狀態**：全部完成 ✅
