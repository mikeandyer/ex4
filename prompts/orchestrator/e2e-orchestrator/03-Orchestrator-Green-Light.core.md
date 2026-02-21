# TDD 綠燈階段：讓 E2E 測試通過 (Orchestrator Version)

## 目標

在 TDD 紅燈階段已經建立 Orchestrator Service 骨架、Setup Given、Bridge Steps 並確認失敗。現在進入綠燈階段：

**分兩個 Stage 實作，不斷 trial-and-error 直到所有測試變綠。**

| Stage | 目標 | 測試範圍 |
|-------|------|---------|
| **Stage 1: Pipeline** | 實作 Pipeline 編排邏輯 | 管線隔離測試 |
| **Stage 2: API Wiring** | 修改 create API 串接自動部署 | 整合測試 |

---

## Orchestrator 綠燈的核心特色

與 System-Actor Domain Service 綠燈的關鍵差異：

| 面向 | System-Actor 綠燈 | Orchestrator 綠燈 |
|------|-------------------|-------------------|
| 實作內容 | 業務邏輯（查詢、驗證、更新） | **串接邏輯 + API 串接** |
| 操作對象 | Ports + Repositories | **其他 Domain Services** |
| 錯誤處理 | raise ValueError | **try/except → 呼叫 HandleFailure Service** |
| API 修改 | 不修改 API | **Stage 2 修改 create API** |
| 編排機制 | 無 | **由 Feature File 描述指定** |

---

## 前置檢查：一致性對齊分析（不可跳過）

在寫任何實作程式碼之前，必須先確認測試確實是紅的。

━━━━━━━━━━━━━━━━━━━━
### 第零階段：紅燈確認（Red-Light Confirmation）
━━━━━━━━━━━━━━━━━━━━

執行 Orchestrator Feature 的測試，確認所有 Scenario 失敗。

**GO 條件**：
- 整合測試：API 步驟 PASSED，但最終狀態不符
- 隔離測試：Setup Given PASSED，Orchestrator When 步驟 FAILED（NotImplementedError）
- 所有 Scenario 都 FAILED，沒有意外通過

**NO-GO 條件**：
- Setup Given 步驟 FAILED → 既有 Service 有問題，先修復
- 整合測試的 API 步驟 FAILED → 既有 User-Actor API 有問題，先修復
- 有 Scenario 意外 PASSED → 調查原因

━━━━━━━━━━━━━━━━━━━━
### 第一階段：理解編排需求
━━━━━━━━━━━━━━━━━━━━

**仔細閱讀 Feature File 的描述區塊**，確認：

1. **編排機制**：Feature File 指定了什麼機制？
   - 同步（try/except chain）
   - Celery / BullMQ（task queue）
   - Temporal / Prefect（workflow engine）
   - Event-driven（pub/sub）

2. **串接順序**：哪些 Services 按什麼順序執行？

3. **錯誤處理**：失敗時呼叫什麼 Service？傳什麼參數？

4. **成功/失敗的定義**：
   - `操作成功` = Orchestrator 完成執行（即使部署 FAILED）
   - `操作失敗` = Orchestrator 無法啟動（前置條件不滿足）

---

## 核心原則

### 0. 測試驅動開發的鐵律

**必須透過執行自動化測試來驗證實作是否完成，絕不猜測。**

- 每完成一個步驟，立即執行測試
- 無需詢問使用者，直接執行測試指令
- 根據測試結果決定下一步行動
- 絕不假設測試會通過
- 絕不詢問「測試通過了嗎？」

### 1. 最小增量開發原則

只寫讓測試通過所需的最少程式碼。先 Stage 1 再 Stage 2。

### 2. Trial-and-Error 流程

```
Stage 1 循環（管線隔離測試）：
1. 執行隔離測試
2. 看錯誤訊息 → 理解失敗原因
3. 寫最少的程式碼修正
4. 再次執行測試
5. 還有錯誤？回到步驟 2
6. 隔離測試全部通過？進入 Stage 2

Stage 2 循環（整合測試）：
7. 執行整合測試
8. 看錯誤訊息 → 理解失敗原因
9. 修改 API 端點串接部署
10. 再次執行測試
11. 還有錯誤？回到步驟 8
12. 整合測試通過？進入完成驗證

完成驗證（回歸測試）：
13. 執行所有測試
14. 所有測試通過？完成綠燈！
15. 有測試失敗？回到對應的 Stage
```

---

## Stage 1: Pipeline Implementation（管線隔離測試）

### 目標

實作 Pipeline 的 `execute()`，讓管線隔離測試通過。

### 根據 Feature File 描述選擇實作方式

**Feature File 的描述區塊是你的實作指南。** 根據描述選擇對應的實作方式：

#### 方式 A：同步編排（Feature File 未指定特殊機制時的預設方式）

依序呼叫 Domain Services，用 try/except 捕獲異常，失敗時呼叫 HandleFailure Service。

#### 方式 B：Task Queue（Feature File 指定 Celery/BullMQ 時）

同樣的串接邏輯，但在 worker 中執行。

#### 方式 C：Workflow Engine（Feature File 指定 Temporal/Prefect 時）

使用 Workflow 定義，每步為一個 Activity。

**重要**：以上只是概念分類。**以 Feature File 的描述為準**，不要假設編排機制。

---

## Stage 2: API Wiring（整合測試）

### 目標

修改 create API 端點，讓建立資源後自動觸發 Pipeline，使整合測試通過。

### 為什麼需要 API Wiring？

Feature File 描述：
> 當使用者透過 API 建立資源後，系統**自動**執行完整流程

目前 API 只建立資源記錄但不觸發部署。

### 實作步驟

#### Step 1: 修改 API 端點接收部署參數

整合測試的 create request 包含部署參數。API 端點需要從 request body 讀取這些參數。

#### Step 2: 在 API 端點串接 Pipeline

建立資源後，如果 request 包含部署參數，自動呼叫 Pipeline。

#### Step 3: 確保 API Response 不受影響

修改後的 API 應該仍然回傳相同的 status code + 資源資訊。部署在回傳前完成的（同步），
所以整合測試的後續查詢會看到部署後的最終狀態。

### 向下相容

- 確保部署參數是可選的（不帶部署參數時不觸發部署）
- 既有的 create 測試不帶部署參數，所以不應該觸發部署
- 執行全部測試確認沒有破壞既有功能

---

## 常見錯誤修復

### Stage 1 常見錯誤

#### NotImplementedError
**原因**：Orchestrator Service 的 execute() 尚未實作
**修復**：替換 `raise NotImplementedError` 為串接邏輯

#### 最終狀態不符
**原因**：Orchestrator 沒有正確串接所有 Services
**修復**：確認 Services 的呼叫順序正確，確認每個 Service 收到正確的參數

#### 失敗場景：狀態不是 FAILED
**原因**：Orchestrator 的 try/except 沒有正確捕獲異常
**修復**：確認 except 捕獲了 child service 拋出的 ValueError，確認 HandleFailure 被正確呼叫

#### 失敗日誌不符
**原因**：HandleFailure 收到的 failed_step 不正確
**修復**：確認 current_step 在每個 Service 呼叫前被正確更新

### Stage 2 常見錯誤

#### 狀態不符（API 未觸發部署）
**原因**：API 端點沒有呼叫 Pipeline
**修復**：在 create API 端點中，建立資源後呼叫 pipeline.execute()

#### 部署參數解析失敗
**原因**：API 端點沒有正確讀取 request body 的部署參數

#### 無法建立 Pipeline
**原因**：在 API 層無法組裝 Pipeline 的依賴
**修復**：參考測試環境中如何組裝 Pipeline

#### 既有測試失敗
**原因**：修改 API 後影響了既有測試
**修復**：確保部署參數是可選的

---

## 完成條件

### Stage 1 完成
- 執行隔離測試 → 全部通過

### Stage 2 完成
- 執行整合測試 → 全部通過

### 最終驗證（必須）
- 執行 Orchestrator Feature → 全部通過
- 執行總回歸測試 → 所有已完成紅燈的測試通過
- 沒有破壞既有功能

---

## 不需要

- 程式碼優雅（留給重構階段）
- 效能優化（留給重構階段）
- 建立新的 Ports、Fakes、Models（重用既有的）
- 測試沒要求的額外功能
- 詢問使用者「測試通過了嗎？」（直接執行測試確認）
- 只跑特定測試就宣稱完成（必須執行總回歸測試）

---

## 記住

1. **先 Stage 1，後 Stage 2** — 先讓 Pipeline 在隔離環境中工作，再串接 API
2. **讀 Feature File 描述** — 它告訴你用什麼編排機制
3. **Orchestrator 呼叫 Services，不呼叫 Ports** — 它是協調者，不是執行者
4. **錯誤處理是核心** — try/except + HandleFailure 是 Orchestrator 的關鍵邏輯
5. **API Wiring 要向下相容** — 不帶部署參數的 create 不應觸發部署（保護既有測試）
6. **測試驅動你** — 看測試錯誤決定下一步
7. **最小實作** — 按順序呼叫 Services + 捕獲異常 + API 串接，就這樣

**完成判定標準**：
```
Stage 1: 隔離測試通過 → Pipeline 實作完成
                ↓
Stage 2: 整合測試通過 → API 串接完成
                ↓
         執行總回歸測試
                ↓
   所有已完成紅燈的測試通過
                ↓
         真正完成綠燈！
```

完成綠燈後，進入重構階段 → `04-Orchestrator-Refactoring`

## Code Patterns

> 技術棧相關的 Pipeline Python 程式碼、FastAPI 端點修改、behave 指令，請參考 `tech-stacks/${TECH_STACK}/03-green-light.patterns.md`

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E BDD Version 2.0
