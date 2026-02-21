# 05 Infrastructure Discovery — Playwright + React + Vite Patterns

## Tech Stack

- TypeScript + Playwright + playwright-bdd + React (Vite)

## Mode 1: Playwright + Mock API（現行）

Mock 技術：`page.route()`（Playwright 內建）

```typescript
// Step Definition 中使用 page.route()
await page.route('**/v1/websites', (route) => {
  route.fulfill({
    status: 200,
    contentType: 'application/json',
    body: JSON.stringify([...]),
  });
});
```

## Mode 2: Playwright + Real API — 澄清選項

### 2.1 後端連線

```
Q: Playwright 自動化測試如何連線到真實後端？
- A) behave + SERVER_MODE=uvicorn（environment.py 在背景 thread 啟動 uvicorn）→ localhost:8000（推薦）
- B) Docker Compose（後端 + 資料庫一起啟動）
- C) 連接到已運行的後端（外部管理）
- D) 其他（請說明）
```

### 2.2 Strategy Pattern 實作層級

```
Q: Mock ↔ Real 的切換要在哪個層級實作？
- A) Step Definition 層（Given 步驟判斷 page.route() 或 pass-through）（推薦）
- B) Fixture 層（base.fixture.ts 判斷要不要註冊 catch-all route）
- C) 兩者都需要
- D) 其他（請說明）
```

### 2.3 測試資料設定

```
Q: Mode 2 的 Given 步驟如何設定測試資料？（不再使用 page.route() mock）
- A) 透過後端 API 呼叫（如 POST /v1/domains）— 使用正式 API 建立資料
- B) 透過測試專用 Seed API（如 POST /v1/test/seed）— 後端新增測試 endpoint
- C) 直接操作資料庫（需要 DB 連線）
- D) 我不知道 — 之後再決定
```

### 2.4 場景間清理

```
Q: Mode 2 場景之間如何清理資料？
- A) 呼叫後端 Reset API（如 POST /v1/test/reset）
- B) 每個場景重啟後端（乾淨但慢）
- C) Playwright globalSetup/globalTeardown 管理
- D) 我不知道 — 之後再決定
```

### 2.5 Playwright Config 擴展

```
Q: Mode 2 的 Playwright 設定如何管理？
- A) 同一個 playwright.config.ts，用 project 區分 mock / real（推薦）
     → `npx playwright test` 一個指令同時跑 Mock + Real 兩個 project
     → 任一 project 失敗 → 整體失敗（CI 友好）
     → @mock-only 場景用 project-level grepInvert 自動跳過
- B) 獨立的 playwright.real.config.ts
     → 需要兩次指令才能驗證兩種模式
- C) 環境變數控制行為（USE_REAL_API=1）
     → 需要兩次指令才能驗證兩種模式
- D) 其他（請說明）
```

### 2.6 @mock-only 場景處理

```
Q: 這些 @mock-only 場景在 Real 模式下如何處理？
- A) Playwright project-level grepInvert — Real project 自動跳過 @mock-only 標記的場景（推薦，需搭配 2.5 選項 A）
- B) 自訂 beforeEach skip — Step Definition 中判斷環境變數跳過
- C) 不處理 — Real 模式也嘗試跑，失敗就算 expected failure
- D) 其他（請說明）
```

## Mode 3: MCP + Mock API — 澄清選項

### 3.1 Mock 技術

**MCP 控制真實 Chrome，無法使用 Playwright 的 `page.route()`。** 需要替代方案：

```
Q: Mode 3 如何提供 Mock API？
- A) MSW（Mock Service Worker）— 安裝在前端 dev server，攔截 fetch()（推薦）
- B) 獨立 Mock Server（如 json-server / msw/node）— 監聽獨立 port
- C) Vite Plugin Mock — 在 Vite dev server 層攔截 API 請求
- D) 我不知道 — 之後再決定
```

### 3.2 Mock 資料來源

```
Q: Mode 3 的 Mock 資料從哪來？
- A) 靜態 JSON fixtures（與 Playwright mock 共用同一組資料）（推薦）
- B) 動態生成（每次啟動隨機產生）
- C) 從後端 api.yml 自動生成
- D) 其他（請說明）
```

### 3.3 啟動流程

```
Q: Mode 3 如何啟動？
- A) npm run dev:mock — 啟動 Vite + MSW（推薦）
- B) 分別啟動 Vite + Mock Server
- C) 其他（請說明）
```

## Mode 4: MCP + Real API — 澄清選項

### 4.1 後端啟動

```
Q: Mode 4 如何啟動後端？（與 Mode 2 可能相同）
- A) behave + SERVER_MODE=uvicorn（environment.py 管理完整生命週期）（推薦）
- B) Docker Compose
- C) 其他（請說明）
```

### 4.2 前端啟動

```
Q: Mode 4 如何啟動前端？
- A) npm run dev — 標準 Vite dev server（推薦）
- B) npm run dev:real — 帶有 Real API proxy 設定
- C) 其他（請說明）
```

## `${FRONTEND_INFRA_DECISION_PATH}` 範例格式

```markdown
# Frontend Infrastructure Tech Stack Decision

> 此文件由 05-Frontend-Infrastructure-Tech-Stack-Discovery 產出。
> 06-Frontend-Real-API-Strategy 讀取 Mode 2 決策。
> 07-Frontend-MCP-Testing-Guide 讀取 Mode 3 + Mode 4 決策。

## 決策日期
<date>

## 測試模式矩陣

|  | Mock API | Real API |
|---|---|---|
| **Playwright（自動化）** | Mode 1 ✅ 現行 | Mode 2: <enabled/skip> |
| **MCP Browser（互動式）** | Mode 3: <enabled/skip> | Mode 4: <enabled/skip> |

## 後端 Server Mode（唯讀參考）

> 以下資訊來自後端 ${BACKEND_INFRA_DECISION_PATH}，前端不負責實作。

| 項目 | 值 |
|------|---|
| Server 技術 | uvicorn（整合在 environment.py 中） |
| 啟動指令 | `SERVER_MODE=uvicorn USE_REAL_ADAPTERS=1 behave specs/features/ --no-capture` |
| 監聽 URL | http://localhost:8000 |

## Mode 1: Playwright + Mock API（現行）

- **狀態**: active
- **Mock 技術**: page.route()（Playwright 內建）

## Mode 2: Playwright + Real API

- **狀態**: enabled / skip
- **後端連線**: <由用戶決定>
- **後端 URL**: http://localhost:8000
- **Strategy Level**: Step Definition 層 / Fixture 層 / 兩者
- **測試資料設定**: API 呼叫 / Seed API / 直接 DB
- **場景間清理**: Reset API / 重啟 / globalSetup
- **Playwright Config**: project 區分 / 獨立 config / 環境變數
- **切換環境變數**: USE_REAL_API=1
- **@mock-only 處理**: grepInvert / beforeEach skip / 不處理
- **驗證指令**:
  - Mock 模式: `cd ${SPECS_ROOT_DIR} && npx bddgen && npx playwright test --project=mock`
  - Real 模式: `cd ${SPECS_ROOT_DIR} && npx bddgen && npx playwright test --project=real`
  - 兩者同時: `cd ${SPECS_ROOT_DIR} && npx bddgen && npx playwright test`

### Strategy Pattern 設計

```
                 TestDataStrategy (interface)
                ┌────────────────────────────┐
                │ setupGivenData(page, ...)  │
                │ shouldMockApi(): boolean   │
                └──────────┬─────────────────┘
                           │
             ┌─────────────┴─────────────┐
             ▼                           ▼
  MockTestDataStrategy          RealTestDataStrategy
  (page.route() mock)           (call real API / seed)
```

## Mode 3: MCP + Mock API

- **狀態**: enabled / skip
- **Mock 技術**: MSW / Mock Server / Vite Plugin
- **Mock 資料來源**: 靜態 JSON / 動態生成 / api.yml
- **啟動方式**: npm run dev:mock / 分別啟動
- **npm 套件**: <由用戶決定>

## Mode 4: MCP + Real API

- **狀態**: enabled / skip
- **後端啟動**: environment.py + SERVER_MODE=uvicorn / Docker Compose
- **前端啟動**: npm run dev / npm run dev:real
- **啟動流程**:
  1. `SERVER_MODE=uvicorn USE_REAL_ADAPTERS=1 behave specs/features/ --no-capture`
  2. cd frontend && npm run dev
  3. 使用 MCP 工具操作 Chrome（localhost:5173）
```

---

**適用框架**：TypeScript + Playwright + playwright-bdd + React (Vite)
**文件建立日期**：2026-02-18
**文件版本**：Frontend-Actor E2E Playwright-BDD Version 1.0
