---
name: frontend-real-api-strategy
description: Implement Strategy Pattern to switch tests between Mock API (Mode 1) and Real API (Mode 2). Same .feature files, different data sources.
args: See arguments.core.yml + ${TECH_STACK_DIR}/arguments.yml
input: ${FRONTEND_INFRA_DECISION_PATH} (Mode 2 decisions) + existing test fixtures + test config + Backend startup script
output: Strategy Pattern implementation + updated test config
---

# Frontend Real API Strategy：讓同一組 Feature 跑在真實後端上

## 目標

在 TDD 綠燈階段已經用 Mock API（Mode 1）通過所有測試。現在進入 Real API 階段：

**讀取 `${FRONTEND_INFRA_DECISION_PATH}` 的 Mode 2 決策，使用 Strategy Pattern 將 Mock API 替換為 Real API 呼叫，讓同一組 Feature File 跑在真實後端上，所有測試必須通過。**

---

## 前置條件

### 1. `${FRONTEND_INFRA_DECISION_PATH}` 必須存在且 Mode 2 = enabled

本階段 **不決定技術棧**，只根據已有的決策實作。

- 若該檔案不存在 → **停止並告知用戶先執行 05 階段**
- 若 Mode 2 = skip → **停止並告知用戶 Mode 2 未啟用**

### 2. 後端 Server Mode 已就緒

- 後端 system-actor 06 已整合 Server Mode 支援
- 若後端尚未支援 → **停止並告知用戶先完成後端 Real Adapter 階段**

### 3. Mode 1 綠燈確認

- 所有自動化測試必須在 Mock 模式下 100% 通過

**從 `${FRONTEND_INFRA_DECISION_PATH}` 讀取的關鍵資訊**：

| 欄位 | 用途 |
|------|------|
| 後端 URL | 決定 Real API 的連線目標 |
| Strategy Level | 決定在 Step Definition 層還是 Fixture 層實作切換 |
| 測試資料設定 | 決定 Given 步驟如何建立測試資料（API 呼叫 / Seed API / DB） |
| 場景間清理 | 決定 after each 如何清理 |
| 測試設定 | 決定如何管理 Mock / Real 兩組設定 |
| @mock-only 處理 | 決定 Real 模式如何跳過僅限 Mock 的場景 |
| 驗證指令 | 決定如何驗證兩種模式都 100% 通過 |

---

## 設計模式：Strategy Pattern（非 if/else）

### 為什麼用 Strategy Pattern？

在 Step Definition 中切換 Mock ↔ Real 時，**不使用 if/else 散落四處**，而是使用 Strategy Pattern：

```
                 TestDataStrategy (interface)
                ┌────────────────────────────────────┐
                │ setupApiResponse(page, resource,   │
                │                  data)             │
                │ setupApiError(page, resource,      │
                │               statusCode)          │
                │ shouldRegisterCatchAll(): boolean   │
                │ cleanup(): Promise<void>           │
                └──────────┬─────────────────────────┘
                           │
             ┌─────────────┴─────────────┐
             ▼                           ▼
  MockTestDataStrategy          RealTestDataStrategy
  (mock API 攔截)               (call real API to seed)
  (register catch-all)          (no catch-all)
  (no cleanup needed)           (call reset API)
```

### MockTestDataStrategy（Mode 1，現行邏輯）

- `setupApiResponse()` → 註冊 mock 回應
- `setupApiError()` → 回傳錯誤 status
- `shouldRegisterCatchAll()` → `true`（未 mock 的 API 永不回應）
- `cleanup()` → 無操作

### RealTestDataStrategy（Mode 2，新增）

- `setupApiResponse()` → 呼叫真實後端 API 建立測試資料（根據決策文件的「測試資料設定」）
- `setupApiError()` → 呼叫真實後端 API 設定錯誤狀態，或跳過（某些錯誤場景可能不適用）
- `shouldRegisterCatchAll()` → `false`（所有 API 請求都打到真實後端）
- `cleanup()` → 根據決策文件的「場景間清理」執行

### 好處

- **Single Responsibility**：每個 Strategy 封裝自己的資料設定邏輯
- **Open-Closed**：新增 Strategy 不修改 Step Definition
- **if/else 只出現一次**：在 fixture setup 選擇策略
- **同一組 .feature 兩種模式都能跑**

---

## 前置檢查：一致性對齊分析（不可跳過）

━━━━━━━━━━━━━━━━━━━━
### 【強制原則】
━━━━━━━━━━━━━━━━━━━━

1. **`${FRONTEND_INFRA_DECISION_PATH}` 存在且 Mode 2 = enabled**
2. **Mode 1 綠燈確認**：所有測試 100% 通過（Mock 模式）
3. **後端支援 Server Mode**
4. **只有分析結論為 GO 時，才可開始實作**

━━━━━━━━━━━━━━━━━━━━
### 【分析順序（不可跳過）】
━━━━━━━━━━━━━━━━━━━━

```
第零階段：決策文件確認（Decision Confirmation）
  → 讀取 ${FRONTEND_INFRA_DECISION_PATH}
  → 確認 Mode 2 = enabled
  → 若 Mode 2 = skip → NO-GO
第一階段：綠燈確認（Green-Light Confirmation）
  → 執行所有自動化測試
  → 任何 FAILED 都是 NO-GO
第二階段：後端就緒確認
  → 確認後端支援 Server Mode
  → 決策：GO / NO-GO
```

---

## 核心原則

### 0. 測試驅動開發的鐵律

**必須透過執行自動化測試來驗證實作是否完成，絕不猜測。**

- **每完成一個步驟，立即執行測試**
- **無需詢問使用者，直接下達測試指令**
- **根據測試結果決定下一步行動**
- 絕不假設測試會通過

**測試執行策略**：

1. **Mock 模式（回歸）**：確保 Strategy 切入沒有破壞 Mode 1
2. **Real API 模式（驗證）**：用真實後端跑所有 Feature
3. **完成驗證**：兩種模式都必須 100% 通過

### 1. 從決策文件驅動實作

```
${FRONTEND_INFRA_DECISION_PATH} 說什麼 → 06 就做什麼
${FRONTEND_INFRA_DECISION_PATH} 沒說的 → 06 不做
```

### 2. 實作順序

```
1. 定義 TestDataStrategy interface
2. 建立 MockTestDataStrategy（封裝現有 mock 邏輯）
3. 建立 RealTestDataStrategy（根據決策文件實作）
4. 修改基礎 fixture（Strategy 注入 + 條件式 catch-all）
5. 修改 Step Definitions（Given 步驟委派給 Strategy）
6. 更新測試設定（根據決策文件）
7. （若需要）更新 npm scripts
```

---

## Step Definition 修改原則

### Given 步驟的 Strategy 委派

**修改前**（Mode 1 only）：直接在 Given 步驟中使用 mock API 攔截
**修改後**（Strategy Pattern）：委派給 `world.strategy.setupApiResponse()`

### 基礎 fixture 的修改

**修改前**：固定註冊 catch-all route
**修改後**：根據 Strategy 決定是否註冊 catch-all，將 strategy 注入 world

---

## RealTestDataStrategy 的挑戰

### 1. Given 步驟的語意轉換

Mock 模式的 Given 步驟是「設定 API 會回傳什麼」，Real 模式則是「確保後端有這些資料」。

| Mock（Mode 1） | Real（Mode 2） |
|---|---|
| mock 攔截 → 假裝有網站 | 呼叫真實 API → 真的建立網站 |
| mock 攔截 → 假裝有訂閱 | 透過 Seed API 建立訂閱 |

### 2. 某些 Given 步驟在 Real 模式下可能不適用

例如 `Given API 回傳錯誤 500` — 真實後端不會主動回傳 500。
這些場景可以：
- 標記為 `@mock-only`，Real 模式跳過
- 使用後端的 Fault Injection API

**這些決策記錄在 `${FRONTEND_INFRA_DECISION_PATH}` 中。**

### 3. 認證

Mock 模式的認證是設定 token。
Real 模式需要真實的 JWT Token，可能需要：
- 呼叫後端登入 API 取得 Token
- 使用測試用固定 Token

---

## Trial-and-Error 流程

```
開發循環：
1. 讀取 ${FRONTEND_INFRA_DECISION_PATH} → 了解 Mode 2 決策
2. 建立 Strategy interface + MockTestDataStrategy + RealTestDataStrategy
3. 修改基礎 fixture → Strategy 注入
4. 修改 Step Definitions → Strategy 委派

Mock 模式回歸測試：
5. 執行全部測試
   → 確認 Mode 1 沒有被破壞
   → 有失敗？修正 Strategy 接入點

Real API 模式測試（逐 feature）：
6. 啟動後端（另一個 terminal）
7. 執行 Real API 模式測試 --grep "feature-name"
   → 看錯誤 → 修正 RealTestDataStrategy → 再測試
8. （依此類推，逐一 Feature 驗證）

完成驗證（使用 ${FRONTEND_INFRA_DECISION_PATH} 的「驗證指令」）：
9. Mock 模式回歸測試 → 100% 通過
10. Real API 模式測試 → 100% 通過（扣除 @mock-only）
    → 兩種模式都 100% 通過
```

---

## 為什麼同一組 Feature File 兩種模式都能通過

| Scenario 類型 | Mock 模式 (Mode 1) | Real API 模式 (Mode 2) |
|---|---|---|
| 正常資料顯示 | mock 回傳假資料 | 後端 API 回傳真實資料（Given 步驟已建立） |
| API 錯誤處理 | mock 回傳 error | 後端注入錯誤 / @mock-only 跳過 |
| 表單提交成功 | mock 攔截 POST | POST 打到真實後端，驗證結果 |
| Loading 狀態 | catch-all 讓請求永遠不回應 | 可能需要特殊處理（或 @mock-only） |

**核心**：Step Definition 只依賴 Strategy interface，不關心背後是 Mock 還是 Real。

---

## 完成條件

Real API Strategy 階段完成的標準：

**開發階段**：
- TestDataStrategy interface 定義完整
- MockTestDataStrategy 封裝原有 mock 邏輯（行為不變）
- RealTestDataStrategy 根據決策文件實作
- 基礎 fixture 正確注入 Strategy
- Step Definitions 委派給 Strategy

**完成驗證（必須）**：
- **Mock 模式回歸測試** → 100% 通過
- **Real API 模式測試** → 100% 通過（扣除 @mock-only 標記的場景）
- 沒有破壞既有功能
- Strategy Pattern 結構清晰

**不需要**：
- 程式碼優雅（留給重構階段）
- 效能優化
- 實作 MCP 測試（那是 07 的職責）
- 自行決定技術棧（一切以 `${FRONTEND_INFRA_DECISION_PATH}` 為準）
- 實作後端啟動腳本（那是 system-actor 06 的職責）

---

## 記住

1. **讀取 `${FRONTEND_INFRA_DECISION_PATH}`** — 技術決策不在這裡做
2. **Strategy Pattern** — 不是 if/else。if/else 只出現在 `createStrategy()`
3. **同一組 .feature** — Mock 和 Real 共用同一組 Feature File
4. **catch-all route 是關鍵** — Mock 模式要，Real 模式不要
5. **兩種模式都要通過** — Mock 回歸 + Real API 驗證
6. **後端由 system-actor 管** — 前端只負責連線，不負責後端 Server Mode 的實作

**完成判定標準**：
```
${FRONTEND_INFRA_DECISION_PATH} Mode 2 = enabled
         ↓
Mock 模式回歸通過
         ↓
Real API 模式通過
         ↓
   真正完成 Frontend Real API Strategy！
```

完成後，可回到重構階段，或進入 07-Frontend-MCP-Testing-Guide 實作 MCP 測試模式。

---

**設計模式**：Strategy Pattern（Mock ↔ Real API 切換）+ Decision-Driven Implementation

## Code Patterns

框架特定的 TypeScript interface、Strategy 實作、base.fixture.ts 修改、playwright.config.ts、USE_REAL_API 環境變數請參考：
`${TECH_STACK_DIR}/06-real-api-strategy.patterns.md`
