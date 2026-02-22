# Event Storming: Application Passwords Domain Services

> 本 ES 探索的是 Application Passwords 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/application-passwords/` 下各 `.feature` 檔案。

---

## Actors

- **ApplicationPasswordsController** [系統]: Application Passwords REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### ApplicationPassword

> 應用程式密碼記錄，持久化於 WordPress 用戶的 `usermeta` 中。每筆記錄代表一組授予第三方應用程式 REST API 存取權的憑證。密碼以雜湊值儲存，明文永遠不儲存於系統中。

| 屬性 | 說明 |
|------|------|
| `uuid` | 應用程式密碼的唯一識別碼（UUID 格式），由系統自動產生 |
| `app_id` | 應用程式識別碼（UUID 格式），建立時可指定或由系統自動產生；建立後不可變更 |
| `name` | 應用程式密碼的顯示名稱，用於識別用途；至少 1 個字元，不得全為空白字元 |
| `password_hash` | 密碼明文的單向雜湊值，用於認證時比對；明文不儲存於系統中 |
| `created` | 建立時間（ISO 8601 格式），由系統自動設為建立當下時間 |
| `last_used` | 最後使用時間（ISO 8601 格式），初始為 null；每次透過此密碼成功認證時自動更新 |
| `last_ip` | 最後使用時的 IP 位址，初始為 null；每次透過此密碼成功認證時自動更新 |
| `user_id` | 所屬用戶的 ID，關聯至 WordPress 用戶記錄 |

---

## Commands

### CreateApplicationPassword

- **Actor**: ApplicationPasswordsController
- **Aggregate**: ApplicationPassword
- **參數**: `requester_id`, `requester_role`, `user_id`, `name`, `app_id`（可選）
- **Description**:
  - What: 為指定用戶建立一組新的應用程式密碼；系統自動產生密碼明文（chunked 格式，如 `xxxx xxxx xxxx xxxx xxxx xxxx`），以雜湊值持久化，並在本次回應中一次性返回密碼明文。
  - Why: 讓第三方應用程式能透過 REST API 安全存取用戶帳號，而無需暴露用戶主要密碼。
  - When: ApplicationPasswordsController 收到建立應用程式密碼的 HTTP 請求並完成認證後，呼叫本服務。

#### Rules

- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務）
  - 目標用戶（`user_id`）必須存在，否則視為資源不存在
  - `requester_id` 必須等於 `user_id`（擁有者），或 `requester_role` 為 Administrator；否則拒絕
- 前置（參數）:
  - `name` 為必填，至少 1 個字元，不得全為空白字元
  - `app_id` 若提供，必須為 UUID 格式；若未提供，由系統自動產生
- 後置（狀態）:
  - 新的 ApplicationPassword 記錄建立並持久化於目標用戶的 `usermeta`
  - `uuid` 由系統自動產生
  - `app_id` 使用請求者提供的值，或由系統自動產生
  - `created` 設為當前時間
  - `last_used` 與 `last_ip` 初始為 null
  - `password_hash` 為自動產生密碼明文的雜湊值
  - 密碼明文僅在本次回應中以 chunked 格式返回，之後永遠無法再取得

---

### GetApplicationPassword

- **Actor**: ApplicationPasswordsController
- **Aggregate**: ApplicationPassword
- **參數**: `requester_id`, `requester_role`, `user_id`, `uuid`
- **Description**:
  - What: 取得指定用戶的特定應用程式密碼之中繼資料（不含密碼明文）。
  - Why: 讓控制器能回傳特定應用程式密碼的狀態，例如最後使用時間與 IP。
  - When: ApplicationPasswordsController 收到取得單一應用程式密碼的 HTTP 請求並完成認證後，呼叫本服務。

#### Rules

- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務）
  - 目標用戶（`user_id`）必須存在，否則視為資源不存在
  - 指定的應用程式密碼（`uuid`）必須存在於該用戶下，否則視為資源不存在
  - `requester_id` 必須等於 `user_id`（擁有者），或 `requester_role` 為 Administrator；否則拒絕
- 前置（參數）:
  - `user_id` 為必填
  - `uuid` 為必填
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳欄位：`uuid`、`app_id`、`name`、`created`、`last_used`、`last_ip`
  - 密碼明文永遠不包含在回應中

---

### ListApplicationPasswords

- **Actor**: ApplicationPasswordsController
- **Aggregate**: ApplicationPassword
- **參數**: `requester_id`, `requester_role`, `user_id`, `context`（可選，預設 `view`）
- **Description**:
  - What: 取得指定用戶的所有應用程式密碼列表（無分頁，一次返回全部），依 `context` 參數控制回應欄位。
  - Why: 讓控制器能回傳該用戶所有已授權的第三方應用程式密碼清單。
  - When: ApplicationPasswordsController 收到列出應用程式密碼的 HTTP 請求並完成認證後，呼叫本服務。

#### Rules

- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務）
  - 目標用戶（`user_id`）必須存在，否則視為資源不存在
  - `requester_id` 必須等於 `user_id`（擁有者），或 `requester_role` 為 Administrator；否則拒絕
- 前置（參數）:
  - `user_id` 為必填
  - `context` 若提供，必須為 `view`、`edit`、`embed` 其中之一；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 不支援分頁，一律回傳目標用戶的所有應用程式密碼
  - 若用戶無應用程式密碼，回傳空陣列
  - `view` / `edit` context 回傳完整欄位（`uuid`、`app_id`、`name`、`created`、`last_used`、`last_ip`）
  - `embed` context 僅回傳精簡欄位（`uuid`、`name`）
  - 密碼明文永遠不包含在回應中

---

### UpdateApplicationPassword

- **Actor**: ApplicationPasswordsController
- **Aggregate**: ApplicationPassword
- **參數**: `requester_id`, `requester_role`, `user_id`, `uuid`, `name`
- **Description**:
  - What: 更新指定應用程式密碼的 `name` 欄位；`app_id` 在建立後不可變更。
  - Why: 讓控制器能更新應用程式密碼的顯示名稱。
  - When: ApplicationPasswordsController 收到更新應用程式密碼的 HTTP 請求並完成認證後，呼叫本服務。

#### Rules

- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務）
  - 目標用戶（`user_id`）必須存在，否則視為資源不存在
  - 指定的應用程式密碼（`uuid`）必須存在於該用戶下，否則視為資源不存在
  - `requester_id` 必須等於 `user_id`（擁有者），或 `requester_role` 為 Administrator；否則拒絕
- 前置（參數）:
  - `user_id` 為必填
  - `uuid` 為必填
  - `name` 若提供，至少 1 個字元
  - `app_id` 為不可變更欄位；即使傳入 `app_id`，系統應忽略該值
- 後置（狀態）:
  - ApplicationPassword 的 `name` 欄位更新為新值
  - 其他欄位（`uuid`、`app_id`、`created`、`password_hash`、`last_used`、`last_ip`）保持不變
  - 回傳更新後的完整中繼資料，不含密碼明文（包含 `uuid`、`app_id`、`name`、`created`）

---

### DeleteApplicationPassword

- **Actor**: ApplicationPasswordsController
- **Aggregate**: ApplicationPassword
- **參數**: `requester_id`, `requester_role`, `user_id`, `uuid`
- **Description**:
  - What: 永久刪除指定用戶的特定應用程式密碼（無回收桶）。
  - Why: 讓控制器能撤銷特定第三方應用程式的 REST API 存取權限。
  - When: ApplicationPasswordsController 收到刪除單一應用程式密碼的 HTTP 請求並完成認證後，呼叫本服務。

#### Rules

- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務）
  - 目標用戶（`user_id`）必須存在，否則視為資源不存在
  - 指定的應用程式密碼（`uuid`）必須存在於該用戶下，否則視為資源不存在
  - `requester_id` 必須等於 `user_id`（擁有者），或 `requester_role` 為 Administrator；否則拒絕
- 前置（參數）:
  - `user_id` 為必填
  - `uuid` 為必填
- 後置（狀態）:
  - 指定的 ApplicationPassword 記錄從目標用戶的 `usermeta` 中永久刪除，無法復原
  - 刪除後以相同 `uuid` 查詢，視為資源不存在

---

### DeleteAllApplicationPasswords

- **Actor**: ApplicationPasswordsController
- **Aggregate**: ApplicationPassword
- **參數**: `requester_id`, `requester_role`, `user_id`
- **Description**:
  - What: 永久刪除指定用戶的所有應用程式密碼（無回收桶）；回傳被刪除的數量。
  - Why: 讓控制器能一次性撤銷所有第三方應用程式的 REST API 存取權限。
  - When: ApplicationPasswordsController 收到刪除全部應用程式密碼的 HTTP 請求並完成認證後，呼叫本服務。

#### Rules

- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務）
  - 目標用戶（`user_id`）必須存在，否則視為資源不存在
  - `requester_id` 必須等於 `user_id`（擁有者），或 `requester_role` 為 Administrator；否則拒絕
- 前置（參數）:
  - `user_id` 為必填
- 後置（狀態）:
  - 目標用戶的所有 ApplicationPassword 記錄從 `usermeta` 中永久刪除，無法復原
  - 若用戶原本就無應用程式密碼，操作仍視為成功，回傳 `count: 0`
  - 刪除後查詢應用程式密碼列表應回傳空陣列

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CreateApplicationPassword | `application-passwords-create-application-password.feature` | POST `/wp/v2/users/{user_id}/application-passwords` |
| GetApplicationPassword | `application-passwords-get-application-password.feature` | GET `/wp/v2/users/{user_id}/application-passwords/{uuid}` |
| ListApplicationPasswords | `application-passwords-list-application-passwords.feature` | GET `/wp/v2/users/{user_id}/application-passwords` |
| UpdateApplicationPassword | `application-passwords-update-application-password.feature` | PUT/PATCH `/wp/v2/users/{user_id}/application-passwords/{uuid}` |
| DeleteApplicationPassword | `application-passwords-delete-application-password.feature` | DELETE `/wp/v2/users/{user_id}/application-passwords/{uuid}` |
| DeleteAllApplicationPasswords | `application-passwords-delete-all-application-passwords.feature` | DELETE `/wp/v2/users/{user_id}/application-passwords` |
