# 05 Infrastructure Discovery — Cucumber-js + Playwright + Next.js Patterns

## Tech Stack

- TypeScript + Cucumber-js + Playwright + Next.js (App Router)

## Mode 1: Playwright + Mock API（現行）

Mock 技術：`this.page.route()`（Playwright 內建）

```typescript
// Step Definition 中使用 this.page.route()
await this.page.route('**/v1/websites', (route) => {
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
Q: Cucumber-js + Playwright 測試如何連線到真實後端？
- A) cucumber-js hooks（BeforeAll 在背景 thread 啟動 Next.js dev server）→ localhost:3000（推薦）
- B) Docker Compose（後端 + 資料庫一起啟動）
- C) 連接到已運行的後端（外部管理）
- D) 其他（請說明）
```

### 2.2 Strategy Pattern 實作層級

```
Q: Mock ↔ Real 的切換要在哪個層級實作？
- A) Step Definition 層（Given 步驟判斷 this.page.route() 或 pass-through）（推薦）
- B) Hooks 層（hooks.ts 判斷要不要註冊 catch-all route）
- C) 兩者都需要
- D) 其他（請說明）
```

### 2.3 測試資料設定

```
Q: Mode 2 的 Given 步驟如何設定測試資料？（不再使用 this.page.route() mock）
- A) 透過後端 API 呼叫（如 POST /v1/domains）— 使用正式 API 建立資料
- B) 透過測試專用 Seed API（如 POST /v1/test/seed）— 後端新增測試 endpoint
- C) 直接操作資料庫（需要 Prisma / DB 連線）
- D) 我不知道 — 之後再決定
```

### 2.4 場景間清理

```
Q: Mode 2 場景之間如何清理資料？
- A) 呼叫後端 Reset API（如 POST /v1/test/reset）
- B) 每個場景重啟後端（乾淨但慢）
- C) cucumber-js hooks（Before/After）管理
- D) 我不知道 — 之後再決定
```

### 2.5 cucumber-js 設定擴展

```
Q: Mode 2 的設定如何管理？
- A) 同一個 cucumber.js 設定檔，用環境變數區分 mock / real（推薦）
     → `npx cucumber-js` 預設 Mock
     → `USE_REAL_API=1 npx cucumber-js` 啟用 Real
     → @mock-only 場景用 --tags 自動跳過
- B) 獨立的 cucumber.real.js 設定檔
- C) 其他（請說明）
```

### 2.6 @mock-only 場景處理

```
Q: 這些 @mock-only 場景在 Real 模式下如何處理？
- A) cucumber-js --tags 過濾 — `--tags "not @ignore and not @mock-only"`（推薦）
- B) 自訂 Before hook skip — Step Definition 中判斷環境變數跳過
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
- C) Next.js Middleware Mock — 在 Next.js middleware 層攔截 API 請求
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
- A) npm run dev:mock — 啟動 Next.js + MSW（推薦）
- B) 分別啟動 Next.js + Mock Server
- C) 其他（請說明）
```

## Mode 4: MCP + Real API — 澄清選項

### 4.1 後端啟動

```
Q: Mode 4 如何啟動後端？
- A) npm run dev — Next.js dev server（API Routes 即為後端）（推薦）
- B) Docker Compose
- C) 其他（請說明）
```

### 4.2 前端啟動

```
Q: Mode 4 如何啟動前端？
- A) npm run dev — Next.js dev server 同時提供前後端（推薦，Full-Stack Next.js）
- B) 前後端分開啟動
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

## 後端架構（唯讀參考）

> Next.js Full-Stack：前端 + API Routes 共用同一個 dev server。

| 項目 | 值 |
|------|---|
| 框架 | Next.js (App Router) |
| API Routes | src/app/api/ |
| ORM | Prisma |
| 啟動指令 | `npm run dev` |
| 監聽 URL | http://localhost:3000 |

## Mode 1: Playwright + Mock API（現行）

- **狀態**: active
- **Mock 技術**: this.page.route()（Playwright 內建）

## Mode 2: Playwright + Real API

- **狀態**: enabled / skip
- **後端連線**: <由用戶決定>
- **後端 URL**: http://localhost:3000
- **Strategy Level**: Step Definition 層 / Hooks 層 / 兩者
- **測試資料設定**: API 呼叫 / Seed API / 直接 DB
- **場景間清理**: Reset API / 重啟 / hooks 管理
- **cucumber-js Config**: 環境變數 / 獨立設定檔
- **切換環境變數**: USE_REAL_API=1
- **@mock-only 處理**: --tags 過濾 / Before skip / 不處理
- **驗證指令**:
  - Mock 模式: `npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"`
  - Real 模式: `USE_REAL_API=1 npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore and not @mock-only"`

### Strategy Pattern 設計

```
                 TestDataStrategy (interface)
                ┌────────────────────────────┐
                │ setupApiResponse(page, ...) │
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
- **Mock 技術**: MSW / Mock Server / Next.js Middleware
- **Mock 資料來源**: 靜態 JSON / 動態生成 / api.yml
- **啟動方式**: npm run dev:mock / 分別啟動
- **npm 套件**: <由用戶決定>

## Mode 4: MCP + Real API

- **狀態**: enabled / skip
- **後端啟動**: npm run dev（Next.js Full-Stack）/ Docker Compose
- **啟動流程**:
  1. `npm run dev`（Next.js 同時提供前端 + API Routes）
  2. 使用 MCP 工具操作 Chrome（localhost:3000）
```

---

**適用框架**：TypeScript + Cucumber-js + Playwright + Next.js (App Router)
