# Real Adapter 驗證：讓 Orchestrator E2E 測試跑在真實基礎設施上

## 目標

在 TDD 綠燈階段已經用 Fake 通過所有 Orchestrator 測試。現在進入 Real Adapter 驗證階段：

**使用 `USE_REAL_ADAPTERS=1` 執行所有 Orchestrator Feature File，讓 Pipeline 測試跑在真實基礎設施上，所有測試必須通過。**

---

## 與 System-Actor 06-Real-Adapter 的差異

| 面向 | System-Actor 06 | Orchestrator 05（本文件） |
|------|-----------------|--------------------------|
| 建立 Real Adapter | ✅ 實作 `app/adapters/real_*.py` | ❌ **不建立**（已存在） |
| 建立 Strategy Pattern | ✅ 實作 ABC + Fake/Real Strategy | ❌ **不建立**（已存在） |
| 修改 environment.py | ✅ 接入 Strategy Pattern | ❌ **不修改**（已接入） |
| 核心工作 | 建立基礎設施 + 驗證 | **純驗證 + 修復整合問題** |

**為什麼 Orchestrator 需要單獨驗證 Real Adapter？**

Pipeline 串接多個 Domain Services，每個 Service 在 System-Actor 06 階段已經個別通過 Real Adapter 測試。
但**串接後**可能出現 Fake 無法捕捉的整合問題：

| 問題類型 | 範例 |
|---------|------|
| 跨 Service 資料流 | CreateDatabase 建立的 MySQL DB，DeployWordPressContainer 的 WordPress 容器能否真正連接？ |
| Docker 網路拓撲 | WordPress 容器透過 `host.docker.internal:{port}` 連 MySQL，port 是否正確？ |
| 真實操作時序 | Fake 操作瞬間完成，Real 操作需要啟動時間，Pipeline 的 try/except 是否能正確處理超時？ |
| 資源清理順序 | 先停 Docker 容器再 DROP DATABASE？順序錯誤可能造成資源洩漏 |
| DNS + Nginx 串接 | ConfigureDNS Pipeline 的 DNS 記錄 → Nginx 路由 → 存取驗證，真實環境是否端對端通過？ |

---

## 前置條件（不可跳過）

### 1. Strategy Pattern 已存在

確認以下檔案存在：

```
${HELPERS_DIR}/adapter_strategy.py       ← ABC
${HELPERS_DIR}/fake_adapter_strategy.py   ← Fake Strategy
${HELPERS_DIR}/real_adapter_strategy.py   ← Real Strategy
${ADAPTERS_DIR}/real_*.py                            ← Real Adapter 實作
```

若不存在 → **停止，先完成 System-Actor 的 05-Infrastructure-Tech-Stack-Discovery + 06-Real-Adapter**。

### 2. Fake 模式所有測試通過

```bash
python3 -m behave ${ALL_FEATURES_DIR}/ --tags="~@ignore" --no-capture
```

所有非 `@ignore` 的測試必須 100% 通過。任何 FAILED 都是 NO-GO。

### 3. Orchestrator Feature File 已完成綠燈

確認以下 Feature File 在 Fake 模式下全部通過：

```
${ORCHESTRATOR_FEATURE_DIR}/install-wordpress-pipeline.feature
${ORCHESTRATOR_FEATURE_DIR}/configure-dns-pipeline.feature
${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature
```

---

## 核心原則

### 0. 測試驅動開發的鐵律

**必須透過執行自動化測試來驗證，絕不猜測。**

- ✅ **每完成一個修復，立即執行測試**
- ✅ **無需詢問使用者，直接下達 `behave` 指令**
- ✅ **根據測試結果決定下一步行動**
- ❌ **絕不假設測試會通過**

### 1. 不建立新的基礎設施

本階段不需要：
- ❌ 建立新的 Real Adapter
- ❌ 修改 Strategy Pattern
- ❌ 修改 environment.py 的 Strategy 接入點
- ❌ 更新 requirements.txt

若需要以上任何操作，代表 System-Actor 06 階段不完整，**先回去完成 06**。

### 2. 修改範圍僅限 Pipeline + Step Definitions

如果 Real Adapter 模式下 Orchestrator 測試失敗，修改範圍僅限：
- Pipeline 的串接邏輯（`${SERVICES_DIR}/` 中的 Pipeline 類別）
- Step Definitions（`${STEP_DEFINITIONS_DIR}/` 中的 Orchestrator Steps）
- Real Adapter 的 bug fix（`${ADAPTERS_DIR}/real_*.py`）— 僅限修復，不重構

---

## 執行流程

### Step 1: Fake 模式回歸確認

先確認 Fake 模式沒有問題：

```bash
python3 -m behave ${ALL_FEATURES_DIR}/ --tags="~@ignore" --no-capture
```

必須 100% 通過才繼續。

### Step 2: Phase A — Happy-Path 驗證（Real Adapter 模式）

**先讓成功路徑通過。** Happy-path 是 Real Adapter 最有價值的驗證 — 真實資料從第一個 Service 流經整條 Pipeline，到最後一個 Service。

按照從小到大的順序：

#### 2.1 子管線：InstallWordPressPipeline — Happy Path

```bash
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/install-wordpress-pipeline.feature --no-capture --name "系統完成 InstallWordPress 子管線"
```

**驗證重點**：真實 MySQL 資料庫建立 → 真實 WordPress Docker 容器部署 → 容器能連上該資料庫 → 健康檢查通過

**預期可能的整合問題**：
- WordPress 容器無法連線到 MySQL Testcontainer（Docker 網路拓撲：`host.docker.internal:{port}`）
- 健康檢查超時（真實 WordPress 啟動較慢，需要重試）

#### 2.2 子管線：ConfigureDNSPipeline — Happy Path

```bash
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/configure-dns-pipeline.feature --no-capture --name "系統完成 ConfigureDNS 子管線"
```

**驗證重點**：真實 Cloudflare DNS 記錄建立 → 真實 Nginx 路由註冊 → DNS 存取驗證通過

**預期可能的整合問題**：
- Cloudflare API 認證問題（`.env` 未載入）
- DNS 記錄建立後，Nginx 路由與 DNS 存取驗證的時序

#### 2.3 頂層管線：DeploymentPipeline — Happy Path

```bash
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --no-capture --name "系統完成完整部署流程"
```

**驗證重點**：完整鏈路 Provision → InstallWP（CreateDB → DeployContainer → Verify） → ConfigureWP → ConfigureDNS（CreateDNS → RegisterRoute → VerifyAccess）

**預期可能的整合問題**：
- 跨子管線的資料流：InstallWP 產出的 container port → ConfigureDNS 的 Nginx 路由指向
- 完整鏈路耗時較長，超時處理

### Step 3: Phase B — 所有 Scenarios 驗證（Real Adapter 模式）

**Happy Path 通過後，執行所有 Scenarios（含失敗場景）。** 失敗場景驗證 `set_available(False)` 在 Real Adapter 上的行為是否與 Fake 一致。

#### 3.1 子管線：InstallWordPressPipeline — All Scenarios

```bash
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/install-wordpress-pipeline.feature --no-capture
```

**失敗場景驗證重點**：
- `共享 MySQL 狀態為 "unavailable"` → Real MySQL 的 `set_available(False)` 生效，不嘗試真實連線
- `Docker Engine 狀態為 "unavailable"` → Real Docker 的 `set_available(False)` 生效
- `WordPress 容器健康檢查狀態為 "failing"` → Real HttpHealthCheck 的 override 生效

#### 3.2 子管線：ConfigureDNSPipeline — All Scenarios

```bash
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/configure-dns-pipeline.feature --no-capture
```

**失敗場景驗證重點**：
- `Cloudflare API 狀態為 "auth_failed"` → Real DNS 的 `set_available(False)` 生效
- `已建立的網站的子網域已有 DNS 記錄` → Real DNS 的 `add_existing_record()` 在真實環境中正確運作
- `共享 Nginx 狀態為 "unavailable"` → Real Nginx 的 `set_available(False)` 生效
- 資源清理：失敗場景中途建立的真實資源是否正確清理

#### 3.3 頂層管線：DeploymentPipeline — All Scenarios

```bash
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --no-capture
```

**失敗場景驗證重點**：
- 基礎設施不可用 → 部署停在 INSTALL_WORDPRESS 步驟
- 資料庫不可用 → 部署停在 CONFIGURE_WORDPRESS 步驟
- DNS 記錄已存在 → 部署停在 CONFIGURE_DNS 步驟
- 失敗日誌在 Real Adapter 模式下是否正確記錄已完成 + 失敗步驟
- **關鍵**：Pipeline 的 try/except 在真實環境中捕獲的 exception message 是否與 Feature File 預期一致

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

兩種模式都必須 100% 通過：

```bash
# Fake 模式回歸測試
python3 -m behave ${ALL_FEATURES_DIR}/ --tags="~@ignore" --no-capture

# Real Adapter 模式 — Orchestrator Features
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/ --no-capture

# Real Adapter 模式 — 全部 Features（完整回歸）
USE_REAL_ADAPTERS=1 python3 -m behave ${ALL_FEATURES_DIR}/ --tags="~@ignore" --no-capture
```

---

## 常見整合問題與修復

### Docker 網路拓撲

**問題**：WordPress 容器無法連線到 MySQL Testcontainer
**原因**：MySQL Testcontainer 的 mapped port 在 Fake 模式下不存在，Pipeline 串接時 port 可能不正確
**修復**：確認 `RealDocker` 收到的 `mysql_network_port` 是 MySQL Testcontainer 的實際 mapped port

### 操作時序

**問題**：WordPress 容器剛啟動，健康檢查就失敗
**原因**：Fake 模式下操作瞬間完成，Real 模式下 WordPress 需要啟動時間
**修復**：確認 `RealDocker.check_http()` 有足夠的重試次數和間隔

### set_available() 一致性

**問題**：失敗場景在 Real Adapter 模式下行為不同
**原因**：Real Adapter 的 `set_available(False)` 必須讓 `is_available()` 直接回傳 `False`，不嘗試真實連線
**修復**：確認 Real Adapter 的 `_available_override` 邏輯正確

### 資源清理不完整

**問題**：前一個 Scenario 的真實資源（Docker 容器、MySQL 資料庫）洩漏到下一個 Scenario
**原因**：Pipeline 串接多個 Service，cleanup 順序可能不正確
**修復**：確認 `RealAdapterStrategy.cleanup_scenario()` 的清理順序（先 Docker → 再 DNS → 再 Nginx → 最後 MySQL）

### Cloudflare API 認證

**問題**：ConfigureDNS Pipeline 在 Real Adapter 模式下認證失敗
**原因**：`.env` 檔案未載入或 API Token 過期
**修復**：確認 `RealAdapterStrategy.setup()` 中 `load_dotenv()` 正確執行

---

## 完成條件

### 開發階段
- ✅ 所有 Orchestrator Feature File 在 `USE_REAL_ADAPTERS=1` 模式下通過

### 完成驗證（必須）
- ✅ **Fake 模式回歸測試** `python3 -m behave ${ALL_FEATURES_DIR}/ --tags="~@ignore"` → 100% 通過
- ✅ **Real Adapter 模式** `USE_REAL_ADAPTERS=1 python3 -m behave ${ALL_FEATURES_DIR}/ --tags="~@ignore"` → 100% 通過
- ✅ 沒有破壞既有功能（System-Actor + User-Actor 測試仍通過）

### 不需要
- ❌ 建立新的 Real Adapter
- ❌ 修改 Strategy Pattern 結構
- ❌ 修改 environment.py 的 Strategy 接入點
- ❌ 效能優化（Real Adapter 較慢是正常的）
- ❌ 只跑一種模式就宣稱完成（兩種模式都必須通過）

---

## 記住

1. **Strategy Pattern 已存在** — 本階段不建立新基礎設施，只驗證和修復
2. **逐一 Feature 驗證** — 從子管線到頂層管線，由小到大
3. **串接是價值所在** — 個別 Service 通過不代表串接後也通過，這就是本階段存在的意義
4. **兩種模式都要通過** — Fake 回歸 + Real Adapter 驗證
5. **修復範圍最小化** — 只改 Pipeline 邏輯、Step Definitions、或 Real Adapter 的 bug

**完成判定標準**：
```
前置條件確認 ✅
     ↓
Phase A: Happy-Path（子管線 → 頂層管線）Real Adapter 通過 ✅
     ↓
Phase B: All Scenarios（子管線 → 頂層管線）Real Adapter 通過 ✅
     ↓
Fake 模式回歸通過 ✅
     ↓
Real Adapter 全部通過 ✅
     ↓
真正完成 Orchestrator Real Adapter！
```

---

**文件建立日期**：2026-02-16
**文件版本**：Orchestrator E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
**前置階段**：System-Actor 05-Infrastructure-Tech-Stack-Discovery + 06-Real-Adapter
