# Real Adapter 階段：讓 E2E 測試跑在真實基礎設施上 (System-Actor Behave Version)

## 目標

在 TDD 綠燈階段已經用 Fake 通過所有測試。現在進入 Real Adapter 階段：

**讀取 `${INFRA_DECISION_PATH}` 的技術決策，使用 Strategy Pattern 將 Fake 替換為 Real Adapter，讓同一組 Feature File 跑在真實基礎設施上，所有測試必須通過。**

---

## 前置條件：`${INFRA_DECISION_PATH}` 必須存在

本階段 **不決定技術棧**，只根據已有的決策實作。

- `${INFRA_DECISION_PATH}` 由 05-Infrastructure-Tech-Stack-Discovery 階段產出
- 若該檔案不存在，**停止並告知用戶先執行 05 階段**
- 若該檔案存在，讀取並據此實作

**從 `${INFRA_DECISION_PATH}` 讀取的關鍵資訊**：

| 欄位 | 用途 |
|------|------|
| 哪些 Port 需要 Real Adapter | 決定要實作哪些 `real_*.py` |
| 每個 Port 的技術選擇 | 決定 Real Adapter 的實作方式（如 PyMySQL / Docker SDK / Kubernetes Client） |
| Python 套件 | 更新 `requirements.txt` |
| 測試環境策略 | 決定 `RealAdapterStrategy.setup()` 要做什麼（如啟動 Testcontainers） |
| 連線資訊來源 | 決定 Real Adapter `__init__` 的參數從哪來 |
| 網路拓撲 | 決定服務間通訊方式（如 `host.docker.internal` / Kubernetes Service DNS） |
| 生命週期 | 決定 setup / teardown 的粒度（per-session / per-scenario / 外部管理） |

---

## 設計模式：Strategy Pattern（非 if/else）

### 為什麼用 Strategy Pattern？

在 `environment.py` 中切換 Fake ↔ Real Adapter 時，**不使用 if/else 散落四處**，而是使用 Strategy Pattern：

- 定義一個 `AdapterStrategy` 介面（ABC）
- 實作 `FakeAdapterStrategy`（全部使用 Fake）和 `RealAdapterStrategy`（部分使用 Real Adapter）
- `environment.py` 只在一個地方選擇策略，其他地方透過多態呼叫

```
                    AdapterStrategy (ABC)
                   ┌─────────────────────────┐
                   │ setup()                  │  ← before_all 呼叫
                   │ create_externals() → NS  │  ← before_scenario 呼叫
                   │ cleanup_scenario(NS)     │  ← after_scenario 呼叫
                   │ teardown()               │  ← after_all 呼叫
                   └────────┬────────────────┘
                            │
              ┌─────────────┴─────────────┐
              ▼                           ▼
   FakeAdapterStrategy          RealAdapterStrategy
   (全部 Fake，無 setup)        (根據 infra.md
                                 決定哪些用 Real)
```

### 好處

- **Single Responsibility**：每個 Strategy 封裝自己的生命週期（啟動、建立、清理、關閉）
- **Open-Closed**：新增 Strategy（如 `GKEAdapterStrategy`、`StagingAdapterStrategy`）不修改 `environment.py`
- **if/else 只出現一次**：在 `before_all` 選擇策略，其餘全靠多態
- **技術無關**：Strategy Pattern 框架不綁定任何特定技術，技術細節由 `infra.md` 驅動

---

## 前置檢查：一致性對齊分析（不可跳過）

在寫任何 Real Adapter 程式碼之前，必須先確認綠燈狀態。

━━━━━━━━━━━━━━━━━━━━
### 【強制原則】
━━━━━━━━━━━━━━━━━━━━

1. **`${INFRA_DECISION_PATH}` 存在**：技術決策已完成
2. **綠燈確認**：所有非 `@ignore` 的測試必須 100% 通過（Fake 模式）
3. **Port Interface 完整性**：Real Adapter 實作的每個方法必須在 Port Interface（ABC）中定義
4. **只有分析結論為 GO 時，才可開始實作 Real Adapter**

━━━━━━━━━━━━━━━━━━━━
### 【分析順序（不可跳過）】
━━━━━━━━━━━━━━━━━━━━

```
第零階段：決策文件確認（Decision Confirmation）
  → 讀取 ${INFRA_DECISION_PATH}
  → 確認哪些 Port 需要 Real Adapter、使用什麼技術
  → 若檔案不存在 → NO-GO，先執行 05
第一階段：綠燈確認（Green-Light Confirmation）
  → 執行所有非 @ignore 測試（Fake 模式），確認 100% 通過
  → 任何 FAILED 都是 NO-GO
第二階段：Port Interface × Fake × Real Adapter 方法一致性
  → 確認 Real Adapter 需要實作的方法與 Port Interface 完全一致
  → 確認 Fake 和 Real 的 set_available() / cleanup() 方法簽名一致
  → 決策：GO / NO-GO
```

---

## 核心原則

### 0. 測試驅動開發的鐵律

**必須透過執行自動化測試來驗證實作是否完成，絕不猜測。**

- ✅ **每完成一個步驟，立即執行測試**
- ✅ **無需詢問使用者，直接下達 `behave` 指令**
- ✅ **根據測試結果決定下一步行動**
- ❌ **絕不假設測試會通過**

**測試執行策略**：

1. **Fake 模式（開發中）**：確保 Real Adapter 程式碼沒有破壞既有邏輯
   ```bash
   behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
   ```

2. **Real Adapter 模式（驗證）**：用真實基礎設施跑所有 Feature
   ```bash
   USE_REAL_ADAPTERS=1 behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
   ```

3. **完成驗證**：兩種模式都必須 100% 通過
   ```bash
   # Fake 模式回歸測試
   behave ${ALL_FEATURES_DIR}/ --tags=~@ignore

   # Real Adapter 模式
   USE_REAL_ADAPTERS=1 behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
   ```

### 1. 從 `${INFRA_DECISION_PATH}` 驅動實作

**所有技術決策來自決策文件，不自行假設。** 實作時：

1. **讀取決策文件** — 識別哪些 Port 標記為 `adapter: real`
2. **對每個 Real Port** — 讀取其「技術」「Python 套件」「測試環境」「連線資訊」「網路備註」「生命週期」
3. **據此實作** — Real Adapter 的 `__init__` 參數、內部實作、setup/teardown 全部由決策驅動

```
infra.md 說什麼 → 06 就做什麼
infra.md 沒說的 → 06 不做
```

### 2. Strategy Pattern 實作順序

按照以下順序實作：

```
1. 更新 requirements.txt
   → 從 ${INFRA_DECISION_PATH} 讀取所有 Real Port 的 Python 套件
   → 新增到 requirements.txt

2. 建立 Real Adapter 類別（app/adapters/）
   → 對每個 adapter: real 的 Port，建立對應的 Real Adapter
   → 實作 Port Interface 的每個方法（根據決策文件的技術選擇）
   → 加入 set_available()（Given 步驟需要）
   → 加入 cleanup()（after_scenario 需要）

3. 建立 AdapterStrategy ABC（specs/features/helpers/）（若尚未存在）
   → 定義 setup / create_externals / cleanup_scenario / teardown

4. 建立 FakeAdapterStrategy（若尚未存在）
   → 將 environment.py 現有的 Fake 建立邏輯搬過來

5. 建立 RealAdapterStrategy
   → setup: 根據決策文件的「測試環境」和「生命週期」決定初始化邏輯
   → create_externals: 根據決策文件建立 Real Adapter（adapter: real）+ Fake（adapter: fake）
   → cleanup_scenario: 呼叫所有 Real Adapter 的 cleanup()
   → teardown: 根據決策文件的「生命週期」決定清理邏輯

6. 修改 environment.py
   → before_all: 選擇策略（唯一的 if/else）
   → before_scenario: context.external = strategy.create_externals()
   → after_scenario: strategy.cleanup_scenario(context.external)
   → after_all: strategy.teardown()
```

### 3. Real Adapter 必須支援的測試方法

Real Adapter 除了實作 Port Interface 的方法外，還必須支援：

| 方法 | 用途 | 呼叫者 |
|------|------|--------|
| `set_available(bool)` | 模擬外部服務不可用 | Given 步驟（如 `共享 MySQL 狀態為 "unavailable"`） |
| `cleanup()` | 清理場景中建立的真實資源 | `after_scenario` via `RealAdapterStrategy.cleanup_scenario()` |

**`set_available()` 設計**：
- Real Adapter 內部維護一個 `_available_override` 旗標
- 當 `set_available(False)` 被呼叫時，`is_available()` 直接回傳 `False`，不檢查真實連線
- 這讓前置條件失敗的 Scenario 不需要真的關閉外部服務

**`cleanup()` 設計**：
- Real Adapter 追蹤所有在場景中建立的資源（databases、containers、records 等）
- `cleanup()` 逐一清除，然後重設 `_available_override`

### 4. 網路拓撲

**從 `${INFRA_DECISION_PATH}` 的「網路備註」欄位讀取。** 不同技術棧有不同的網路需求：

| 技術棧 | 典型網路拓撲 |
|--------|-------------|
| 本機 Docker | `host.docker.internal`（macOS）或 Docker Network |
| Kubernetes | Service DNS（如 `mysql.default.svc.cluster.local`） |
| 雲端服務 | 公網 endpoint 或 VPC 內部 IP |
| 本機安裝 | `localhost:{port}` |

**AI 不預設任何網路拓撲**，一切以決策文件為準。

---

## 實作流程

### Step 1: 讀取決策文件

讀取 `${INFRA_DECISION_PATH}`，整理出：

```
需要 Real Adapter 的 Ports:
  - <PortName1>: 技術=<tech>, 套件=<packages>, 環境=<env>, 生命週期=<lifecycle>
  - <PortName2>: 技術=<tech>, 套件=<packages>, 環境=<env>, 生命週期=<lifecycle>

繼續使用 Fake 的 Ports:
  - <PortName3>
  - <PortName4>
```

### Step 2: 更新 requirements.txt

從決策文件收集所有 Real Port 的 Python 套件，新增到 `requirements.txt`。

### Step 3: 建立 Real Adapter

對每個需要 Real Adapter 的 Port：

1. 在 `app/adapters/` 中建立 `real_<port_name>.py`
2. 實作 Port Interface 的每個方法（根據決策文件的技術）
3. 加入 `set_available(bool)` 和 `cleanup()`
4. `__init__` 參數根據決策文件的「連線資訊來源」設計

### Step 4: 建立 / 更新 Strategy Pattern

1. **AdapterStrategy ABC**（若尚未存在）：

```python
class AdapterStrategy(ABC):
    @abstractmethod
    def setup(self) -> None: ...
    @abstractmethod
    def create_externals(self) -> SimpleNamespace: ...
    @abstractmethod
    def cleanup_scenario(self, externals: SimpleNamespace) -> None: ...
    @abstractmethod
    def teardown(self) -> None: ...
```

2. **FakeAdapterStrategy**（若尚未存在）：
   - 將 `environment.py` 現有的 Fake 建立邏輯搬過來
   - 所有方法無操作，除了 `create_externals()` 回傳全 Fake

3. **RealAdapterStrategy**（根據決策文件實作）：
   - `setup()`: 根據每個 Real Port 的「測試環境」和「生命週期」決定
     - per-session + Testcontainers → 在 setup 中啟動容器
     - per-session + 外部服務 → 在 setup 中建立連線
     - 外部管理 → setup 無操作
   - `create_externals()`: `adapter: real` 的 Port 使用 Real Adapter，`adapter: fake` 的使用 Fake
   - `cleanup_scenario()`: 對所有 Real Adapter 呼叫 `cleanup()`
   - `teardown()`: 根據生命週期決定
     - per-session + Testcontainers → 停止容器
     - 其他 → 視決策文件而定

### Step 5: 修改 environment.py

**修改原則**：最小改動，Strategy Pattern 接手外部服務的生命週期。

**`before_all()` 末尾加入**：
```python
global _adapter_strategy
if os.environ.get("USE_REAL_ADAPTERS") == "1":
    _adapter_strategy = RealAdapterStrategy()
else:
    _adapter_strategy = FakeAdapterStrategy()
_adapter_strategy.setup()
```

**`before_scenario()` 替換 Fake 建立區塊**：
```python
# 原本的 FakeXxx 建立和 SimpleNamespace 全部替換為：
context.external = _adapter_strategy.create_externals()
```

**`after_scenario()` 最前面加入**：
```python
_adapter_strategy.cleanup_scenario(context.external)
```

**`after_all()` 加入**：
```python
_adapter_strategy.teardown()
```

---

## Trial-and-Error 流程

```
開發循環（Real Adapter）：
1. 讀取 ${INFRA_DECISION_PATH} → 了解技術決策
2. 實作 Real Adapter → app/adapters/real_<name>.py
3. 建立 Strategy → helpers/adapter_strategy.py, fake_adapter_strategy.py, real_adapter_strategy.py
4. 修改 environment.py → Strategy Pattern 接手

Fake 模式回歸測試：
5. behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
   → 確認 Fake 模式沒有被破壞
   → 有失敗？修正 Strategy 接入點

Real Adapter 模式測試：
6. USE_REAL_ADAPTERS=1 behave ${FEATURE_DIR}/<feature1>.feature
   → 看錯誤 → 修正 Real Adapter → 再測試
7. USE_REAL_ADAPTERS=1 behave ${FEATURE_DIR}/<feature2>.feature
   → 看錯誤 → 修正 Real Adapter → 再測試
8. （依此類推，逐一 Feature 驗證）

完成驗證：
9.  behave ${ALL_FEATURES_DIR}/ --tags=~@ignore                       ← Fake 模式
10. USE_REAL_ADAPTERS=1 behave ${ALL_FEATURES_DIR}/ --tags=~@ignore   ← Real Adapter 模式
   → 兩種模式都 100% 通過 ✅ → 完成！
```

---

## 為什麼同一組 Feature File 兩種模式都能通過

| Scenario 類型 | Fake 模式 | Real Adapter 模式 |
|---|---|---|
| 前置條件失敗（服務不可用） | Fake.set_available(False) → is_available() = False | Real.set_available(False) → _available_override = False → is_available() = False |
| 前置條件失敗（業務邏輯） | Domain Service 檢查 → raise ValueError | 完全相同（不涉及 Adapter） |
| 成功路徑 | Fake 模擬操作（記憶體 dict / 假回傳值） | Real Adapter 執行真實操作（SQL / API / Container） |
| 不涉及外部服務的場景 | 純 Domain 邏輯 | 完全相同 |

**核心**：Domain Service 只依賴 Port Interface，不關心背後是 Fake 還是 Real。

---

## 完成條件

Real Adapter 階段完成的標準：

**開發階段**：
- ✅ Real Adapter 類別完整實作 Port Interface（根據 `${INFRA_DECISION_PATH}` 的技術）
- ✅ Strategy Pattern 正確接入 environment.py
- ✅ FakeAdapterStrategy 保持原有行為不變

**完成驗證（必須）**：
- ✅ **Fake 模式回歸測試** `behave ${ALL_FEATURES_DIR}/ --tags=~@ignore` → 100% 通過
- ✅ **Real Adapter 模式測試** `USE_REAL_ADAPTERS=1 behave ${ALL_FEATURES_DIR}/ --tags=~@ignore` → 100% 通過
- ✅ 沒有破壞既有功能
- ✅ Strategy Pattern 結構清晰，未來易擴展

**不需要**：
- ❌ 程式碼優雅（留給重構階段）
- ❌ 效能優化（Real Adapter 可能較慢，這是正常的）
- ❌ 生產環境部署邏輯（Real Adapter 目前只用於測試）
- ❌ 只跑一種模式就宣稱完成（兩種模式都必須通過）
- ❌ 自行決定技術棧（一切以 `${INFRA_DECISION_PATH}` 為準）

---

## 記住

1. **讀取 `${INFRA_DECISION_PATH}`** - 技術決策不在這裡做，這裡只負責實作
2. **Strategy Pattern** - 不是 if/else，是多態。if/else 只出現在 `before_all` 選擇策略
3. **set_available() 是關鍵** - 讓前置條件失敗的 Scenario 不需要真的關閉外部服務
4. **cleanup() 確保隔離** - 每個 Scenario 結束後清理真實資源
5. **兩種模式都要通過** - Fake 模式回歸 + Real Adapter 模式驗證
6. **技術無關** - 同一個 06 prompt 可以用於 Docker、GKE、AWS、任何技術棧

**完成判定標準**：
```
${INFRA_DECISION_PATH} 存在 ✅
         ↓
Fake 模式回歸通過 ✅
         ↓
Real Adapter 模式通過 ✅
         ↓
   真正完成 Real Adapter！
```

完成 Real Adapter 後，可回到重構階段或開始下一個子系統。

---

**文件建立日期**：2026-02-16
**文件版本**：System-Actor E2E Behave BDD Version 2.0
**適用框架**：Python + Behave + SQLAlchemy + 任意基礎設施技術
**設計模式**：Strategy Pattern（Fake ↔ Real Adapter 切換）+ Decision-Driven Implementation
