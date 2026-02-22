# Event Storming: Site Health Tests Domain Services

> 本 ES 探索的是 Site Health Tests 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/wp-site-health-tests/` 下各 `.feature` 檔案。

---

## Actors

- **SiteHealthController** [系統]: Site Health REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### SiteHealthTestResult
> 網站健康檢查測試結果，代表某項系統診斷測試的執行結果。每個測試結果為唯讀，由系統動態產生。

| 屬性 | 說明 |
|------|------|
| `test` | 測試識別碼（如 `background_updates`、`dotorg_communication`） |
| `label` | 測試標籤，人類可讀的摘要說明 |
| `status` | 測試狀態：`good`（正常）、`recommended`（建議改善）、`critical`（嚴重問題） |
| `badge` | 徽章資訊物件，包含 `label`（徽章標籤）與 `color`（徽章顏色） |
| `description` | 測試結果的詳細描述 |
| `actions` | 建議操作說明 |

### DirectorySizes
> 網站各主要目錄的磁碟使用量報告，由系統動態計算產生。所有欄位皆為唯讀。

| 屬性 | 說明 |
|------|------|
| `wordpress_size` | 核心檔案目錄大小，包含 `size`（位元組數值）與 `debug`（人類可讀格式） |
| `uploads_size` | 上傳目錄大小，包含 `size` 與 `debug` |
| `themes_size` | 佈景主題目錄大小，包含 `size` 與 `debug` |
| `plugins_size` | 外掛目錄大小，包含 `size` 與 `debug` |
| `database_size` | 資料庫大小，包含 `size` 與 `debug` |
| `total_size` | 以上所有項目的加總，包含 `size` 與 `debug` |

---

## Get Background Updates Test 領域服務

> 描述父層 `GetBackgroundUpdatesTest` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckSiteHealthPermissions
- **Actor**: SiteHealthController
- **Aggregate**: SiteHealthTestResult
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查看網站健康檢查結果的權限。僅 Administrator 可存取。
  - Why: 網站健康檢查結果包含敏感的系統配置資訊，需限制為最高權限角色。
  - When: SiteHealthController 收到健康檢查請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ExecuteBackgroundUpdatesTest
- **Actor**: SiteHealthController
- **Aggregate**: SiteHealthTestResult
- **參數**: 無
- **Description**:
  - What: 系統執行背景更新健康檢查，診斷自動更新功能是否正常運作。檢查項目包含：自動更新是否啟用、排程任務是否正常、檔案系統是否可寫入、版本控制系統是否干預更新。根據診斷結果回傳 `good`、`recommended` 或 `critical` 狀態。
  - Why: 讓管理者了解系統的自動更新能力是否正常，及時發現並修復阻礙自動更新的問題。
  - When: 系統需診斷背景自動更新功能的健康狀態。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀診斷操作）
  - 回傳結果包含 `test`（值為 `background_updates`）、`label`、`status`、`description`、`badge`（含 `label` 與 `color`）、`actions`
  - `status` 為 `good`、`recommended` 或 `critical` 之一
  - 自動更新功能正常時 `status` 為 `good`
  - 自動更新功能存在可改善項目時 `status` 為 `recommended`
  - 自動更新功能存在嚴重問題時 `status` 為 `critical`

---

## Get Dotorg Communication Test 領域服務

> 描述父層 `GetDotorgCommunicationTest` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDotorgCommunicationPermissions
- **Actor**: SiteHealthController
- **Aggregate**: SiteHealthTestResult
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查看 dotorg 通訊測試結果的權限。僅 Administrator 可存取。
  - Why: 與所有健康檢查端點一致，需限制為 Administrator。
  - When: SiteHealthController 收到 dotorg 通訊測試請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ExecuteDotorgCommunicationTest
- **Actor**: SiteHealthController
- **Aggregate**: SiteHealthTestResult
- **參數**: 無
- **Description**:
  - What: 系統執行 dotorg 通訊健康檢查，診斷伺服器是否能夠正常與外部更新服務通訊。透過向外部更新服務發送請求來驗證連線能力。此通訊對外掛、佈景主題及核心更新檢查至關重要。
  - Why: 讓管理者了解系統是否能夠正常連線至外部更新服務，及時發現網路配置或防火牆問題。
  - When: 系統需診斷與外部更新服務的通訊健康狀態。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀診斷操作）
  - 回傳結果包含 `test`（值為 `dotorg_communication`）、`label`、`status`、`description`、`badge`（含 `label` 與 `color`）、`actions`
  - `status` 為 `good`、`recommended` 或 `critical` 之一
  - 通訊正常時 `status` 為 `good`
  - 通訊存在問題時 `status` 為 `critical`

---

## Get Directory Sizes 領域服務

> 描述父層 `GetDirectorySizes` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDirectorySizesPermissions
- **Actor**: SiteHealthController
- **Aggregate**: DirectorySizes
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查看目錄大小的權限。僅 Administrator 可存取。
  - Why: 目錄大小資訊包含系統儲存空間的詳細資料，需限制為最高權限角色。
  - When: SiteHealthController 收到取得目錄大小的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### CalculateDirectorySizes
- **Actor**: SiteHealthController
- **Aggregate**: DirectorySizes
- **參數**: 無
- **Description**:
  - What: 系統計算各主要目錄的磁碟使用量，包含核心檔案（wordpress_size）、上傳目錄（uploads_size）、佈景主題目錄（themes_size）、外掛目錄（plugins_size）、資料庫（database_size），以及所有項目的加總（total_size）。每個項目包含 `size`（位元組數值）與 `debug`（人類可讀格式）。
  - Why: 讓管理者監控網站的儲存空間使用狀況，及時發現磁碟空間不足等問題。
  - When: 系統需計算並回報各目錄的磁碟使用量。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀計算操作）
  - 回傳結果包含 `wordpress_size`、`uploads_size`、`themes_size`、`plugins_size`、`database_size`、`total_size`
  - 每個項目為物件，包含 `size`（位元組數值）與 `debug`（人類可讀格式字串，如 `50.00 MB`）
  - `total_size` 為其他所有項目的加總

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckSiteHealthPermissions | `wp-site-health-tests-get-background-updates.feature` | GET `/wp/v2/site-health/tests/background-updates` |
| ExecuteBackgroundUpdatesTest | `wp-site-health-tests-get-background-updates.feature` | GET `/wp/v2/site-health/tests/background-updates` |
| CheckDotorgCommunicationPermissions | `wp-site-health-tests-get-dotorg-communication.feature` | GET `/wp/v2/site-health/tests/dotorg-communication` |
| ExecuteDotorgCommunicationTest | `wp-site-health-tests-get-dotorg-communication.feature` | GET `/wp/v2/site-health/tests/dotorg-communication` |
| CheckDirectorySizesPermissions | `wp-site-health-tests-get-directory-sizes.feature` | GET `/wp/v2/site-health/directory-sizes` |
| CalculateDirectorySizes | `wp-site-health-tests-get-directory-sizes.feature` | GET `/wp/v2/site-health/directory-sizes` |
