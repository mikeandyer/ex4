# TDD 綠燈階段：讓 E2E 測試通過 (Orchestrator Version)

## 目標

在 TDD 紅燈階段已經建立 Orchestrator Service 骨架、Setup Given、Bridge Steps 並確認失敗。現在進入綠燈階段：

**分兩個 Stage 實作，不斷 trial-and-error 直到所有測試變綠。**

| Stage | 目標 | 測試範圍 |
|-------|------|---------|
| **Stage 1: Pipeline** | 實作 DeploymentPipelineService 編排邏輯 | 管線隔離測試（6 scenarios） |
| **Stage 2: API Wiring** | 修改 create_website API 串接自動部署 | 整合測試（1 scenario） |

---

## Orchestrator 綠燈的核心特色

與 System-Actor Domain Service 綠燈的關鍵差異：

| 面向 | System-Actor 綠燈 | Orchestrator 綠燈 |
|------|-------------------|-------------------|
| 實作內容 | 業務邏輯（查詢、驗證、更新） | **串接邏輯 + API 串接** |
| 操作對象 | Ports + Repositories | **其他 Domain Services** |
| 錯誤處理 | raise ValueError | **try/except → 呼叫 HandleFailure Service** |
| API 修改 | 不修改 API | **Stage 2 修改 create_website API** |
| 編排機制 | 無 | **由 Feature File 描述指定** |

---

## 前置檢查：一致性對齊分析（不可跳過）

在寫任何實作程式碼之前，必須先確認測試確實是紅的。

━━━━━━━━━━━━━━━━━━━━
### 第零階段：紅燈確認（Red-Light Confirmation）
━━━━━━━━━━━━━━━━━━━━

執行 Orchestrator Feature 的測試，確認所有 Scenario 失敗：

```bash
behave specs/features/orchestrator/deployment-pipeline.feature
```

**GO 條件**：
- ✅ 整合測試：API 步驟 PASSED，但最終狀態不符（PROVISIONING ≠ ACTIVE）
- ✅ 隔離測試：Setup Given PASSED，Orchestrator When 步驟 FAILED（NotImplementedError）
- ✅ 所有 7 個 Scenario 都 FAILED，沒有意外通過

**NO-GO 條件**：
- ❌ Setup Given 步驟 FAILED → 既有 WebsiteService 有問題，先修復
- ❌ 整合測試的 API 步驟 FAILED → 既有 User-Actor API 有問題，先修復
- ❌ 有 Scenario 意外 PASSED → 調查原因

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

- ✅ **每完成一個步驟，立即執行測試**
- ✅ **無需詢問使用者，直接下達 `behave` 指令**
- ✅ **根據測試結果決定下一步行動**
- ❌ **絕不假設測試會通過**
- ❌ **絕不詢問「測試通過了嗎？」**

**測試執行策略**：

```bash
# Stage 1 開發：先跑隔離測試（快速迭代）
behave specs/features/orchestrator/deployment-pipeline.feature --name "管線隔離"

# Stage 2 開發：跑整合測試
behave specs/features/orchestrator/deployment-pipeline.feature --name "整合流程"

# 完成階段：執行全部（總回歸測試）
behave specs/features/ --tags=~@ignore
```

### 1. 最小增量開發原則

只寫讓測試通過所需的最少程式碼。先 Stage 1 再 Stage 2。

### 2. Trial-and-Error 流程

```
Stage 1 循環（管線隔離測試）：
1. 執行隔離測試 → behave ... --name "管線隔離"
2. 看錯誤訊息 → 理解失敗原因
3. 寫最少的程式碼修正
4. 再次執行測試
5. 還有錯誤？回到步驟 2
6. 隔離測試全部通過？進入 Stage 2

Stage 2 循環（整合測試）：
7. 執行整合測試 → behave ... --name "整合流程"
8. 看錯誤訊息 → 理解失敗原因
9. 修改 API 端點串接部署
10. 再次執行測試
11. 還有錯誤？回到步驟 8
12. 整合測試通過？進入完成驗證

完成驗證（回歸測試）：
13. 執行所有測試 → behave specs/features/ --tags=~@ignore
14. 所有測試通過？✅ 完成綠燈！
15. 有測試失敗？回到對應的 Stage
```

---

## Stage 1: Pipeline Implementation（管線隔離測試）

### 目標

實作 `DeploymentPipelineService.execute()`，讓 6 個管線隔離測試通過。

### 根據 Feature File 描述選擇實作方式

**Feature File 的描述區塊是你的實作指南。** 根據描述選擇對應的實作方式：

#### 方式 A：同步編排（Feature File 未指定特殊機制時的預設方式）

```python
class DeploymentPipelineService:
    def execute(self, website_id: str, cpu: int, memory: str, storage: str, infra_type: str) -> None:
        current_step = None
        try:
            self.start_deployment.execute(website_id)

            current_step = "PROVISION_INFRASTRUCTURE"
            self.provision_infrastructure.execute(website_id, cpu, memory, storage, infra_type)

            current_step = "INSTALL_WORDPRESS"
            self.install_wordpress.execute(website_id)

            current_step = "CONFIGURE_WORDPRESS"
            self.configure_wordpress.execute(website_id)

            current_step = "CONFIGURE_DNS"
            self.configure_dns.execute(website_id)

        except Exception as e:
            if current_step:
                self.handle_deployment_failure.execute(
                    website_id=website_id,
                    failed_step=current_step,
                    error_message=str(e),
                )
```

#### 方式 B：Task Queue（Feature File 指定 Celery/BullMQ 時）

```python
# 範例概念 — 依 Feature File 描述調整
from celery import shared_task

@shared_task
def deployment_pipeline_task(website_id, cpu, memory, storage, infra_type):
    # 同樣的串接邏輯，但在 worker 中執行
    ...
```

#### 方式 C：Workflow Engine（Feature File 指定 Temporal/Prefect 時）

```python
# 範例概念 — 依 Feature File 描述調整
@workflow.defn
class DeploymentWorkflow:
    @workflow.run
    async def run(self, website_id, ...):
        await workflow.execute_activity(start_deployment, ...)
        await workflow.execute_activity(provision_infrastructure, ...)
        ...
```

**重要**：以上只是範例。**以 Feature File 的描述為準**，不要假設編排機制。

### Stage 1 完成條件

```bash
behave specs/features/orchestrator/deployment-pipeline.feature --name "管線隔離"
# 6 scenarios passed, 0 failed
```

---

## Stage 2: API Wiring（整合測試）

### 目標

修改 `create_website` API 端點，讓建立網站後自動觸發 `DeploymentPipelineService`，使整合測試通過。

### 為什麼需要 API Wiring？

Feature File 描述：
> 當使用者透過 POST /api/v1/websites 建立網站後，系統**自動**執行完整部署流程

目前 `create_website` API 只建立網站記錄但不觸發部署：

```python
# 目前的 app/api/websites.py（部分）
saved = service.create_website(
    user_id=user_id,
    name=body.get("name"),
    description=body.get("description"),
    industry=body.get("industry"),
)
return JSONResponse(status_code=201, content={...})
# ← 建立後就結束，沒有觸發部署！
```

### 實作步驟

#### Step 1: 修改 API 端點接收部署參數

整合測試的 create request 包含部署參數：

```gherkin
When user "Alice" creates a website with the following details:
  | name               | My Blog    |
  | industry           | TECHNOLOGY |
  | cpu                | 2          |
  | memory             | 4GB        |
  | storage            | 20GB       |
  | infrastructureType | kubernetes |
```

API 端點需要從 request body 讀取這些參數。

#### Step 2: 在 API 端點串接 DeploymentPipelineService

建立網站後，如果 request 包含部署參數，自動呼叫 `DeploymentPipelineService.execute()`：

```python
# app/api/websites.py — 修改 create_website 端點（概念）
saved = service.create_website(
    user_id=user_id,
    name=body.get("name"),
    description=body.get("description"),
    industry=body.get("industry"),
)

# ↓ 新增：如果有部署參數，自動觸發部署
cpu = body.get("cpu")
if cpu is not None:
    deployment_pipeline = _build_deployment_pipeline(db)
    deployment_pipeline.execute(
        website_id=saved.id,
        cpu=int(cpu),
        memory=body.get("memory"),
        storage=body.get("storage"),
        infrastructure_type=body.get("infrastructureType"),
    )

return JSONResponse(status_code=201, content={...})
```

**注意**：上面是概念範例，具體實作取決於：
1. 如何在 API 層取得 `DeploymentPipelineService` 的實例
2. 如何組裝它的依賴（6 個 Domain Services）
3. 測試驅動 — 看 behave 錯誤訊息決定下一步

#### Step 3: 確保 API Response 不受影響

修改後的 API 應該仍然回傳 201 + 網站資訊。部署是在回傳前完成的（同步），
所以整合測試的後續 `GET /api/v1/websites/{id}` 查詢會看到部署後的最終狀態。

### Stage 2 完成條件

```bash
behave specs/features/orchestrator/deployment-pipeline.feature --name "整合流程"
# 1 scenario passed, 0 failed
```

---

## 常見錯誤修復

### Stage 1 常見錯誤

#### NotImplementedError
**原因**：Orchestrator Service 的 execute() 尚未實作
**修復**：替換 `raise NotImplementedError` 為串接邏輯

#### AssertionError（最終狀態不符）
**原因**：Orchestrator 沒有正確串接所有 Services
**修復**：
1. 確認 Services 的呼叫順序正確
2. 確認每個 Service 收到正確的參數
3. 確認 `website_id` 是從 `context.ids` 正確取得的動態 ID

#### AssertionError（失敗場景：狀態不是 FAILED）
**原因**：Orchestrator 的 try/except 沒有正確捕獲異常
**修復**：
1. 確認 `except Exception` 捕獲了 child service 拋出的 ValueError
2. 確認 `handle_deployment_failure.execute()` 被正確呼叫
3. 確認傳入的 `failed_step` 和 `error_message` 正確

#### AssertionError（失敗日誌不符）
**原因**：HandleDeploymentFailure 收到的 `failed_step` 不正確
**修復**：
1. 確認 `current_step` 在每個 Service 呼叫前被正確更新
2. 確認 `current_step` 的值與 Feature File 預期一致（如 `"INSTALL_WORDPRESS"`）

### Stage 2 常見錯誤

#### AssertionError（status = PROVISIONING，非 ACTIVE）
**原因**：API 端點沒有呼叫 `DeploymentPipelineService`
**修復**：在 `create_website` API 端點中，建立網站後呼叫 `deployment_pipeline.execute()`

#### KeyError / TypeError（部署參數解析失敗）
**原因**：API 端點沒有正確讀取 request body 的部署參數
**修復**：確認從 `body.get("cpu")`, `body.get("memory")` 等正確取得參數

#### ImportError / AttributeError（無法建立 DeploymentPipelineService）
**原因**：在 API 層無法組裝 DeploymentPipelineService 的依賴
**修復**：
1. 參考 `environment.py` 中如何組裝 DeploymentPipelineService
2. 在 API 端點中建立相同的依賴鏈
3. 確保所有 6 個 Domain Services 都正確注入

#### 既有 User-Actor 測試失敗
**原因**：修改 `create_website` API 後影響了既有測試
**修復**：
1. 確保部署參數是可選的（`body.get("cpu")` 為 None 時不觸發部署）
2. 既有的 create_website 測試不帶部署參數，所以不應該觸發部署
3. 執行 `behave specs/features/ --tags=~@ignore` 確認沒有破壞既有功能

---

## 完成條件

### Stage 1 完成
- ✅ 執行 `behave ... --name "管線隔離"` → 6 scenarios passed

### Stage 2 完成
- ✅ 執行 `behave ... --name "整合流程"` → 1 scenario passed

### 最終驗證（必須）
- ✅ **執行 `behave specs/features/orchestrator/deployment-pipeline.feature`**
- ✅ **7 scenarios passed, 0 failed**
- ✅ **執行總回歸測試 `behave specs/features/ --tags=~@ignore`**
- ✅ **所有已完成紅燈的測試通過**
- ✅ 沒有破壞既有功能（User-Actor + System-Actor 測試仍通過）

```bash
# Stage 1
behave specs/features/orchestrator/deployment-pipeline.feature --name "管線隔離"

# Stage 2
behave specs/features/orchestrator/deployment-pipeline.feature --name "整合流程"

# 最終驗證（必須）
behave specs/features/ --tags=~@ignore
```

**只有當 `behave specs/features/ --tags=~@ignore` 顯示所有測試 PASSED 時，才算完成綠燈階段。**

---

## 不需要

- ❌ 程式碼優雅（留給重構階段）
- ❌ 效能優化（留給重構階段）
- ❌ 建立新的 Ports、Fakes、Models（重用既有的）
- ❌ 測試沒要求的額外功能
- ❌ 詢問使用者「測試通過了嗎？」（直接執行 behave 確認）
- ❌ 只跑特定測試就宣稱完成（必須執行總回歸測試）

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
Stage 1: 隔離測試通過 ✅ → Pipeline 實作完成
                ↓
Stage 2: 整合測試通過 ✅ → API 串接完成
                ↓
         執行總回歸測試
                ↓
  behave specs/features/ --tags=~@ignore
                ↓
   所有已完成紅燈的測試通過 ✅✅✅
                ↓
         真正完成綠燈！
```

完成綠燈後，進入重構階段 → `04-Orchestrator-Refactoring.md`

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E Behave BDD Version 2.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
