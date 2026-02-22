# UseCase Mapping — application-passwords

> 此文件由 00-UseCase-Mapping-Discovery 產出。
> 01-UseCase-Formulation 階段讀取此文件，產出 UseCase Feature Files。
> 每個 API 端點操作對應一個 UseCase（Always UseCase 原則）。

## 掃描摘要

- API 端點 Feature Files：6 個
- Domain Service Feature Files：6 個
- 自動比對成功：6 / 6（檔名完全一致）

## 對應摘要

| API 端點 Feature File | 對應類型 | Domain Service | 資料依賴 | 失敗處理 |
|----------------------|---------|----------------|---------|---------|
| application-passwords-list-application-passwords | 1:1 | application-passwords-list-application-passwords | 無 | 無（查詢類，例外向上傳遞） |
| application-passwords-create-application-password | 1:1 | application-passwords-create-application-password | 無 | 無（單一服務，例外向上傳遞） |
| application-passwords-get-application-password | 1:1 | application-passwords-get-application-password | 無 | 無（查詢類，例外向上傳遞） |
| application-passwords-update-application-password | 1:1 | application-passwords-update-application-password | 無 | 無（單一服務，例外向上傳遞） |
| application-passwords-delete-application-password | 1:1 | application-passwords-delete-application-password | 無 | 無（單一服務，例外向上傳遞） |
| application-passwords-delete-all-application-passwords | 1:1 | application-passwords-delete-all-application-passwords | 無 | 無（單一服務，例外向上傳遞） |

## 端點詳細對應

### list-application-passwords（GET /api/users/{user_id}/application-passwords）

- **API Feature File**: `application-passwords/application-passwords-list-application-passwords.feature`
- **對應類型**: 1:1
- **Domain Service**:
  1. `application-passwords/domain-services/application-passwords-list-application-passwords.feature`
- **Domain Service 輸入**: `user_id`, `requester_id`, `requester_role`, `context`（選填）
- **Domain Service 輸出**: 應用程式密碼陣列（不含 `password` 明文）
- **資料依賴**: 無
- **失敗處理**: 無（查詢類操作，例外向上傳遞）

---

### create-application-password（POST /api/users/{user_id}/application-passwords）

- **API Feature File**: `application-passwords/application-passwords-create-application-password.feature`
- **對應類型**: 1:1
- **Domain Service**:
  1. `application-passwords/domain-services/application-passwords-create-application-password.feature`
- **Domain Service 輸入**: `user_id`, `requester_id`, `requester_role`, `name`（必填）, `app_id`（選填，須為 UUID 格式）
- **Domain Service 輸出**: 新建立的應用程式密碼記錄（含 `password` 明文，**僅此次回傳**）
- **資料依賴**: 無
- **失敗處理**: 無（單一服務，例外向上傳遞）
- **備註**: `uuid` 與 `app_id`（未提供時）由系統自動產生；`created` 設為當下時間；`last_used`/`last_ip` 初始為 null

---

### get-application-password（GET /api/users/{user_id}/application-passwords/{uuid}）

- **API Feature File**: `application-passwords/application-passwords-get-application-password.feature`
- **對應類型**: 1:1
- **Domain Service**:
  1. `application-passwords/domain-services/application-passwords-get-application-password.feature`
- **Domain Service 輸入**: `user_id`, `uuid`, `requester_id`, `requester_role`
- **Domain Service 輸出**: 應用程式密碼記錄（不含 `password` 明文）
- **資料依賴**: 無
- **失敗處理**: 無（查詢類操作，例外向上傳遞）

---

### update-application-password（PATCH /api/users/{user_id}/application-passwords/{uuid}）

- **API Feature File**: `application-passwords/application-passwords-update-application-password.feature`
- **對應類型**: 1:1
- **Domain Service**:
  1. `application-passwords/domain-services/application-passwords-update-application-password.feature`
- **Domain Service 輸入**: `user_id`, `uuid`, `requester_id`, `requester_role`, `name`（選填）
- **Domain Service 輸出**: 更新後的應用程式密碼記錄（不含 `password` 明文）
- **資料依賴**: 無
- **失敗處理**: 無（單一服務，例外向上傳遞）
- **備註**: `app_id` 為不可變更欄位；即使傳入 `app_id` 也會被忽略

---

### delete-application-password（DELETE /api/users/{user_id}/application-passwords/{uuid}）

- **API Feature File**: `application-passwords/application-passwords-delete-application-password.feature`
- **對應類型**: 1:1
- **Domain Service**:
  1. `application-passwords/domain-services/application-passwords-delete-application-password.feature`
- **Domain Service 輸入**: `user_id`, `uuid`, `requester_id`, `requester_role`
- **Domain Service 輸出**: `{ deleted: true }`
- **資料依賴**: 無
- **失敗處理**: 無（單一服務，例外向上傳遞）

---

### delete-all-application-passwords（DELETE /api/users/{user_id}/application-passwords）

- **API Feature File**: `application-passwords/application-passwords-delete-all-application-passwords.feature`
- **對應類型**: 1:1
- **Domain Service**:
  1. `application-passwords/domain-services/application-passwords-delete-all-application-passwords.feature`
- **Domain Service 輸入**: `user_id`, `requester_id`, `requester_role`
- **Domain Service 輸出**: `{ deleted: true, count: N }`（N 為實際刪除數量，無密碼時為 0）
- **資料依賴**: 無
- **失敗處理**: 無（單一服務，例外向上傳遞）

---

## 結論

`application-passwords` 的所有 6 個端點均為單一 Service UseCase。每個 UseCase 委派至對應的 Domain Service，Domain Service 自身處理完整邏輯（認證驗證、存在性確認、業務規則、持久化）。

每個 UseCase 為簡單委派：`UseCase.execute(params) → DomainService.execute(params) → 回傳結果`。
API 接線（route.ts → UseCase）由 API-Actor 的 05-UseCase-Wiring 步驟負責。
