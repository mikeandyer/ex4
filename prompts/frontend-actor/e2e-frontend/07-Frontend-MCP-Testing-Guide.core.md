---
name: frontend-mcp-testing-guide
description: Guide for interactive browser testing using MCP Chrome DevTools. Covers Mode 3 (Mock API) and Mode 4 (Real API), with Strategy Pattern for setup switching.
args: See arguments.core.yml + ${TECH_STACK_DIR}/arguments.yml
input: ${FRONTEND_INFRA_DECISION_PATH} (Mode 3 + Mode 4 decisions) + Feature Files (as test scenario reference) + MCP Chrome DevTools tools
output: MCP testing infrastructure (Mock setup / startup scripts) + testing guide documentation
---

# Frontend MCP Testing Guide：互動式瀏覽器測試（Mode 3 + Mode 4）

## 目標

建立互動式瀏覽器測試的基礎設施與操作指南。MCP Chrome DevTools 讓你用真實 Chrome 瀏覽器進行 E2E 測試，人工驅動操作、AI 輔助驗證。

**讀取 `${FRONTEND_INFRA_DECISION_PATH}` 的 Mode 3 + Mode 4 決策，建立 MCP 測試所需的基礎設施，並產出操作指南。**

本文件同時涵蓋兩種 MCP 模式：

| | Mode 3: MCP + Mock API | Mode 4: MCP + Real API |
|---|---|---|
| **瀏覽器** | 真實 Chrome（MCP 控制） | 真實 Chrome（MCP 控制） |
| **API 來源** | Mock（Mock Server） | 真實後端 |
| **後端需求** | 無 | 後端服務 + DB |
| **適用場景** | 快速 UI 驗證、前端獨立開發 | 全端整合驗證 |

兩種模式共用同一套 MCP 操作方式，差別只在 **啟動前的環境準備（Strategy）**。

---

## 與自動化測試模式（06）的差異

| 面向 | 自動化測試（06 — Mode 1/2） | MCP（07 — Mode 3/4） |
|------|---------------------------|---------------------|
| 瀏覽器控制 | 自動化 API（headless/headed） | MCP Chrome DevTools（真實 Chrome） |
| 自動化程度 | 全自動（.feature → step → assertion） | 互動式（人工操作 + AI 輔助） |
| Mock 技術 | 測試框架內建攔截 | Mock Server（瀏覽器端攔截） |
| 測試腳本 | Step Definitions | MCP 工具呼叫（take_snapshot, click, fill） |
| 適用時機 | CI/CD、回歸測試 | 探索測試、Demo、Debug |
| Strategy 層級 | Step Definition 層（資料設定） | 環境啟動層（Mock Server vs Real Backend） |

---

## 前置條件

### 1. `${FRONTEND_INFRA_DECISION_PATH}` 必須存在

- 若 Mode 3 = skip 且 Mode 4 = skip → **停止並告知用戶**
- 只實作 enabled 的模式

### 2. MCP Chrome DevTools 可用

- Chrome 瀏覽器已安裝
- MCP Chrome DevTools Server 已設定

### 3. （若 Mode 4）後端 Server Mode 已就緒

- 後端已支援 Server Mode（由後端 system-actor 06 實作）
- 若後端尚未支援 → **停止並告知用戶先完成 system-actor 06**

**從 `${FRONTEND_INFRA_DECISION_PATH}` 讀取的關鍵資訊**：

| 欄位 | 用途 |
|------|------|
| Mode 3 Mock 技術 | 決定如何提供 Mock API |
| Mode 3 Mock 資料來源 | 決定 Mock 資料從哪來 |
| Mode 3 啟動方式 | 決定 npm script |
| Mode 4 後端啟動 | 決定後端啟動方式 |
| Mode 4 前端啟動 | 決定前端啟動方式 |

---

## 設計模式：環境啟動 Strategy

MCP 模式的 Strategy 運作在**環境啟動層**，而非 Step Definition 層：

```
              McpEnvironmentStrategy (interface)
             ┌──────────────────────────────────┐
             │ startBackend(): Promise<void>    │
             │ startFrontend(): Promise<void>   │
             │ getBaseUrl(): string             │
             │ teardown(): Promise<void>        │
             └──────────┬───────────────────────┘
                        │
          ┌─────────────┴─────────────┐
          ▼                           ▼
MockEnvironmentStrategy      RealEnvironmentStrategy
(啟動 Mock Server)           (啟動後端服務)
(啟動前端 dev server)        (啟動前端 dev server)
(無後端清理)                  (後端清理: Reset API)
```

### 為什麼 Strategy 在這個層級？

在自動化測試模式中，Step Definition 程式碼可以在測試中動態切換行為。
但在 MCP 模式中，操作是人工的 — 沒有程式碼在測試中執行。
**唯一可以程式化控制的是「啟動什麼環境」。** 因此 Strategy 在環境啟動層。

---

## Mode 3: MCP + Mock API

### 概念

```
┌─────────────────────────────────┐
│  真實 Chrome 瀏覽器               │
│  ┌─────────────────────────┐    │
│  │  Frontend App            │    │
│  │  ┌───────────────────┐  │    │
│  │  │  Mock Service      │  │    │
│  │  │  攔截所有 API 請求   │  │    │
│  │  └───────────────────┘  │    │
│  └─────────────────────────┘    │
│  localhost:5173                  │
└─────────────────────────────────┘
         ↑ MCP 控制
    take_snapshot
    click, fill
    wait_for
```

### 基礎設施需求

根據 `${FRONTEND_INFRA_DECISION_PATH}` 的 Mode 3 Mock 技術決策，建立對應的 Mock 基礎設施。

### Mock 資料與自動化測試共用

**關鍵原則**：Mode 3 的 Mock 資料應盡可能與 Mode 1 的 mock 資料共用，避免維護兩套。

---

## Mode 4: MCP + Real API

### 概念

```
┌─────────────────────────────────┐     ┌──────────────────────┐
│  真實 Chrome 瀏覽器               │     │  後端服務              │
│  ┌─────────────────────────┐    │     │  localhost:8000       │
│  │  Frontend App            │────┼────→│  Real API + Real DB   │
│  │  fetch('/v1/...')       │    │     │                       │
│  └─────────────────────────┘    │     └──────────────────────┘
│  localhost:5173                  │
└─────────────────────────────────┘
         ↑ MCP 控制
    take_snapshot
    click, fill
    wait_for
```

### 測試資料管理

在 Mode 4 中，後端有真實資料庫。測試前需要設定測試資料：

```
方式 A: 透過 API 呼叫建立資料
方式 B: 透過 Seed API
方式 C: 後端啟動時自帶初始資料
```

---

## MCP 操作模式

### 核心 MCP 工具

不論 Mode 3 或 Mode 4，MCP 操作完全相同：

| MCP 工具 | 用途 |
|----------|------|
| `take_snapshot` | 取得頁面 a11y 樹狀結構（元素 uid） |
| `take_screenshot` | 截圖（視覺確認） |
| `click` | 點擊元素 |
| `fill` | 填入文字 |
| `fill_form` | 填入表單 |
| `press_key` | 按鍵操作 |
| `navigate_page` | 導航到 URL |
| `wait_for` | 等待文字出現 |
| `hover` | hover 元素 |
| `evaluate_script` | 執行 JavaScript |

### 典型測試流程

以 Feature File 為參考，但不是自動執行：

```
1. [navigate_page] → 前往目標頁面
   （Mode 3: Mock Service 自動攔截 API 請求）
   （Mode 4: 真實 API 回應）

2. [take_snapshot] → 查看頁面結構
   → 確認頁面內容

3. [take_screenshot] → 視覺確認

4. 若需要操作：
   [click] uid=xxx → 點擊某個元素
   [fill] uid=yyy, value="test" → 填入文字
   [wait_for] text="成功" → 等待結果

5. 驗證完成，進入下一個 Scenario
```

### 認證處理

MCP 模式下的認證方式：
- 透過 evaluate_script 設定 localStorage
- 透過 UI 操作登入
- 後端自動認證（測試模式）

---

## Strategy 切換

### 切換方式

MCP 測試不需要環境變數切換（因為是人工操作）。
切換只是「啟動不同的環境」。

### 何時用 Mode 3？何時用 Mode 4？

| 情境 | 推薦模式 |
|------|---------|
| 快速驗證 UI 改動 | Mode 3（不需等後端啟動） |
| 驗證前端與後端的整合 | Mode 4 |
| Demo 給非技術人員看 | Mode 3（穩定、可控） |
| Debug 前端 API 呼叫 | Mode 4（看真實 request/response） |
| 驗證 Loading / Error 狀態 | Mode 3（可控制 mock 回應時機） |
| 驗證完整業務流程 | Mode 4 |

---

## 實作順序

```
1. （若 Mode 3 = enabled）建立 Mock API 基礎設施
   → 根據決策文件的 Mock 技術
   → 建立 mock handlers
   → 設定啟動指令

2. （若 Mode 4 = enabled）確認後端可啟動
   → 確認後端 URL 可存取
   → 確認 API 回應正常

3. 驗證 MCP 操作
   → 選擇一個簡單頁面
   → 使用 MCP 工具完成一次完整的瀏覽與驗證
   → 確認 take_snapshot / click / fill / wait_for 都正常運作

4. （若 Mode 3）驗證 Mock 攔截
   → 確認 API 請求被攔截
   → 確認 mock 資料正確顯示在頁面上

5. （若 Mode 4）驗證真實 API
   → 確認前端 API 請求打到後端
   → 確認資料正確顯示
   → 確認 CRUD 操作正常
```

---

## Trial-and-Error 流程

```
環境建立：
1. 讀取 ${FRONTEND_INFRA_DECISION_PATH} → 了解 Mode 3/4 決策
2. （Mode 3）安裝 Mock 技術 + 建立 handlers + 設定 npm script
3. （Mode 4）確認後端 Server Mode 可用

Mode 3 驗證：
4. 啟動前端 + Mock
5. Chrome 開啟前端 URL
6. [MCP take_snapshot] → 確認頁面載入
7. [MCP navigate_page] → 測試各頁面
8. 確認 mock 資料正確顯示

Mode 4 驗證：
9.  啟動後端（terminal 1）
10. 啟動前端（terminal 2）
11. Chrome 開啟前端 URL
12. [MCP take_snapshot] → 確認頁面載入
13. [MCP navigate_page] → 測試各頁面
14. 確認真實 API 資料正確顯示

交叉驗證：
15. Mode 3 和 Mode 4 的同一頁面操作流程應一致
    （差異只在資料來源，UI 行為應相同）
```

---

## 完成條件

MCP Testing Guide 階段完成的標準：

**開發階段**：
- （若 Mode 3）Mock API 基礎設施建立完成
- （若 Mode 3）前端搭配 Mock 可正常運行
- （若 Mode 4）後端 Server Mode 可正常啟動
- （若 Mode 4）前端連線到真實後端正常運作

**驗證（必須）**：
- MCP take_snapshot 可正確取得頁面結構
- MCP click / fill / wait_for 可正常操作
- （Mode 3）Mock API 攔截正常，頁面顯示 mock 資料
- （Mode 4）真實 API 回應正常，頁面顯示真實資料
- 至少完成一個完整 Feature 的 MCP 互動測試

**不需要**：
- 將所有 Feature File 轉為 MCP 腳本（MCP 是互動式，不需自動化）
- 實作自動化測試 Strategy（那是 06 的職責）
- 實作後端 Server Mode 整合（那是 system-actor 06 的職責）
- 自行決定 Mock 技術（一切以 `${FRONTEND_INFRA_DECISION_PATH}` 為準）

---

## 記住

1. **MCP = 互動式** — 不是自動化測試，而是人工操作 + AI 輔助
2. **Strategy 在環境層** — 切換 Mode 3/4 是切換「啟動什麼環境」
3. **Feature File 是參考** — 用來指引要測試什麼，不是自動執行
4. **Mock 資料盡量共用** — 與自動化測試 Mode 1 共用同一組資料
5. **後端由 system-actor 管** — 前端只負責連線
6. **MCP 操作不分 Mode** — take_snapshot / click / fill 在 Mode 3 和 Mode 4 完全一樣

**完成判定標準**：
```
${FRONTEND_INFRA_DECISION_PATH} Mode 3/4 = enabled
         ↓
（Mode 3）Mock Server 啟動成功
         ↓
（Mode 4）Real Backend 啟動成功
         ↓
MCP 操作驗證通過
         ↓
   真正完成 Frontend MCP Testing Guide！
```

完成後，你擁有完整的 4 Mode 測試矩陣，可根據需求自由切換測試模式。

---

**設計模式**：Environment Strategy（Mock ↔ Real 環境切換）

## Code Patterns

框架特定的 MCP 工具對應表、MSW setup、Vite config、uvicorn 指令、MCP 工具範例請參考：
`${TECH_STACK_DIR}/07-mcp-testing-guide.patterns.md`
