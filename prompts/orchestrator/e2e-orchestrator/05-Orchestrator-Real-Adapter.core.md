# Real Adapter 驗證：讓 Orchestrator E2E 測試跑在真實基礎設施上

## 目標

在 TDD 綠燈階段已經用 Fake 通過所有 Orchestrator 測試。現在進入 Real Adapter 驗證階段：

**使用 Real Adapter 模式執行所有 Orchestrator Feature File，讓 Pipeline 測試跑在真實基礎設施上，所有測試必須通過。**

---

## 與 System-Actor Real-Adapter 的差異

| 面向 | System-Actor Real-Adapter | Orchestrator Real-Adapter（本文件） |
|------|-----------------|--------------------------|
| 建立 Real Adapter | 實作 Real Adapter | **不建立**（已存在） |
| 建立 Strategy Pattern | 實作 ABC + Fake/Real Strategy | **不建立**（已存在） |
| 修改測試環境 | 接入 Strategy Pattern | **不修改**（已接入） |
| 核心工作 | 建立基礎設施 + 驗證 | **純驗證 + 修復整合問題** |

**為什麼 Orchestrator 需要單獨驗證 Real Adapter？**

Pipeline 串接多個 Domain Services，每個 Service 在 System-Actor 階段已經個別通過 Real Adapter 測試。
但**串接後**可能出現 Fake 無法捕捉的整合問題：

| 問題類型 | 範例 |
|---------|------|
| 跨 Service 資料流 | CreateDatabase 建立的 MySQL DB，DeployContainer 的容器能否真正連接？ |
| Docker 網路拓撲 | 容器透過 `host.docker.internal:{port}` 連 MySQL，port 是否正確？ |
| 真實操作時序 | Fake 操作瞬間完成，Real 操作需要啟動時間，Pipeline 是否能正確處理超時？ |
| 資源清理順序 | 先停容器再 DROP DATABASE？順序錯誤可能造成資源洩漏 |
| DNS + Nginx 串接 | DNS 記錄 → Nginx 路由 → 存取驗證，真實環境是否端對端通過？ |

---

## 前置條件（不可跳過）

### 1. Strategy Pattern 已存在

確認以下結構存在：
- Adapter Strategy ABC
- Fake Strategy 實作
- Real Strategy 實作
- Real Adapter 實作

若不存在 → **停止，先完成 System-Actor 的 Infrastructure-Tech-Stack-Discovery + Real-Adapter**。

### 2. Fake 模式所有測試通過

所有非 `@ignore` 的測試必須 100% 通過。任何 FAILED 都是 NO-GO。

### 3. Orchestrator Feature File 已完成綠燈

確認所有 Orchestrator Feature File 在 Fake 模式下全部通過。

---

## 核心原則

### 0. 測試驅動開發的鐵律

**必須透過執行自動化測試來驗證，絕不猜測。**

- 每完成一個修復，立即執行測試
- 無需詢問使用者，直接執行測試指令
- 根據測試結果決定下一步行動
- 絕不假設測試會通過

### 1. 不建立新的基礎設施

本階段不需要：
- 建立新的 Real Adapter
- 修改 Strategy Pattern
- 修改測試環境的 Strategy 接入點
- 更新依賴清單

若需要以上任何操作，代表 System-Actor Real-Adapter 階段不完整，**先回去完成**。

### 2. 修改範圍僅限 Pipeline + Step Definitions

如果 Real Adapter 模式下 Orchestrator 測試失敗，修改範圍僅限：
- Pipeline 的串接邏輯
- Step Definitions
- Real Adapter 的 bug fix — 僅限修復，不重構

---

## 執行流程

### Step 1: Fake 模式回歸確認

先確認 Fake 模式沒有問題。必須 100% 通過才繼續。

### Step 2: Phase A — Happy-Path 驗證（Real Adapter 模式）

**先讓成功路徑通過。** Happy-path 是 Real Adapter 最有價值的驗證 — 真實資料從第一個 Service 流經整條 Pipeline，到最後一個 Service。

按照從小到大的順序：

#### 2.1 子管線 Happy Path
**驗證重點**：真實資料庫建立 → 真實容器部署 → 容器能連上該資料庫 → 健康檢查通過

#### 2.2 其他子管線 Happy Path
**驗證重點**：真實 DNS 記錄建立 → 真實路由註冊 → 存取驗證通過

#### 2.3 頂層管線 Happy Path
**驗證重點**：完整鏈路端對端通過

### Step 3: Phase B — 所有 Scenarios 驗證（Real Adapter 模式）

**Happy Path 通過後，執行所有 Scenarios（含失敗場景）。**

失敗場景驗證重點：
- `set_available(False)` 在 Real Adapter 上的行為是否與 Fake 一致
- 資源清理：失敗場景中途建立的真實資源是否正確清理
- Pipeline 的 try/except 在真實環境中捕獲的 exception message 是否與 Feature File 預期一致

### Step 4: Trial-and-Error 修復

每個 Phase / Feature 中遇到失敗時：

```
修復循環：
1. 執行測試 → 看錯誤訊息
2. 分析失敗原因（跨 Service 資料流？Docker 網路？超時？set_available？）
3. 寫最少的修正程式碼
4. 再次執行測試
5. 還有錯誤？回到步驟 1
6. 該 Feature / Phase 全部通過？進入下一個
```

**Phase A → Phase B 的順序很重要**：先讓 Happy Path 通過，確認真實資料流端對端正確，再驗證失敗場景的 override 機制。

### Step 5: 完成驗證

兩種模式都必須 100% 通過。

---

## 常見整合問題與修復

### Docker 網路拓撲
**問題**：容器無法連線到 Testcontainer
**原因**：mapped port 在 Fake 模式下不存在，Pipeline 串接時 port 可能不正確
**修復**：確認 Real Adapter 收到的 network port 是 Testcontainer 的實際 mapped port

### 操作時序
**問題**：容器剛啟動，健康檢查就失敗
**原因**：Fake 模式下操作瞬間完成，Real 模式下需要啟動時間
**修復**：確認健康檢查有足夠的重試次數和間隔

### set_available() 一致性
**問題**：失敗場景在 Real Adapter 模式下行為不同
**原因**：Real Adapter 的 `set_available(False)` 必須讓 `is_available()` 直接回傳 `False`，不嘗試真實連線
**修復**：確認 Real Adapter 的 override 邏輯正確

### 資源清理不完整
**問題**：前一個 Scenario 的真實資源洩漏到下一個 Scenario
**原因**：Pipeline 串接多個 Service，cleanup 順序可能不正確
**修復**：確認清理順序正確

### API 認證
**問題**：Pipeline 在 Real Adapter 模式下認證失敗
**原因**：環境變數未載入或 Token 過期
**修復**：確認環境變數載入正確執行

---

## 完成條件

### 開發階段
- 所有 Orchestrator Feature File 在 Real Adapter 模式下通過

### 完成驗證（必須）
- **Fake 模式回歸測試** → 100% 通過
- **Real Adapter 模式全部測試** → 100% 通過
- 沒有破壞既有功能

### 不需要
- 建立新的 Real Adapter
- 修改 Strategy Pattern 結構
- 修改測試環境的 Strategy 接入點
- 效能優化（Real Adapter 較慢是正常的）
- 只跑一種模式就宣稱完成（兩種模式都必須通過）

---

## 記住

1. **Strategy Pattern 已存在** — 本階段不建立新基礎設施，只驗證和修復
2. **逐一 Feature 驗證** — 從子管線到頂層管線，由小到大
3. **串接是價值所在** — 個別 Service 通過不代表串接後也通過，這就是本階段存在的意義
4. **兩種模式都要通過** — Fake 回歸 + Real Adapter 驗證
5. **修復範圍最小化** — 只改 Pipeline 邏輯、Step Definitions、或 Real Adapter 的 bug

**完成判定標準**：
```
前置條件確認
     ↓
Phase A: Happy-Path（子管線 → 頂層管線）Real Adapter 通過
     ↓
Phase B: All Scenarios（子管線 → 頂層管線）Real Adapter 通過
     ↓
Fake 模式回歸通過
     ↓
Real Adapter 全部通過
     ↓
真正完成 Orchestrator Real Adapter！
```

## Code Patterns

> 技術棧相關的 behave 指令、環境變數、Docker/Testcontainers、uvicorn 等，請參考 `tech-stacks/${TECH_STACK}/05-real-adapter.patterns.md`

---

**文件建立日期**：2026-02-16
**文件版本**：Orchestrator E2E BDD Version 1.0
**前置階段**：System-Actor Infrastructure-Tech-Stack-Discovery + Real-Adapter
