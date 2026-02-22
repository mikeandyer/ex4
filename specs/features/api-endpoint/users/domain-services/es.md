# Event Storming: Users Domain Services

> 本 ES 探索的是 Users 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/users/` 下各 `.feature` 檔案。

---

## Actors

- **UsersController** [系統]: Users REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### User
> 系統用戶記錄，代表一個可登入並操作系統的帳號。每個用戶擁有唯一的 username 和 email，並透過角色（roles）控制其存取權限。密碼以雜湊值儲存，明文不保留於系統中。

| 屬性 | 說明 |
|------|------|
| `id` | 用戶唯一識別碼，由系統自動產生 |
| `username` | 登入名稱，建立後不可變更；必須唯一 |
| `name` | 顯示名稱 |
| `first_name` | 名字 |
| `last_name` | 姓氏 |
| `email` | 電子郵件地址，必須唯一且為有效格式 |
| `url` | 個人網站 URL |
| `description` | 個人簡介 |
| `link` | 用戶的公開頁面連結，由系統自動產生 |
| `locale` | 偏好語系（如 `en_US`、`zh_TW`） |
| `nickname` | 暱稱 |
| `slug` | URL 友善名稱，自動從 username 產生；碰撞時加數字後綴 |
| `registered_date` | 註冊時間（ISO 8601 格式），由系統自動設定 |
| `roles` | 角色陣列（如 `subscriber`、`author`、`editor`、`administrator`） |
| `password_hash` | 密碼明文的單向雜湊值，明文不儲存於系統中 |
| `capabilities` | 用戶能力集合，由角色推導而來 |
| `extra_capabilities` | 額外能力集合 |
| `avatar_urls` | 頭像 URL 物件，包含 24、48、96 三種尺寸 |
| `meta` | 自訂中繼資料 |

---

## Create User 領域服務

> 描述父層 `CreateUser` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckCreateUserPermissions
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備建立用戶的權限。僅 Administrator 可建立新用戶。
  - Why: 用戶建立涉及帳號管理，需限制為最高權限角色，避免未授權的帳號被建立。
  - When: UsersController 收到建立用戶的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateUserInput
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `username`, `email`, `password`, `roles`（可選）, `slug`（可選）
- **Description**:
  - What: 系統驗證建立用戶的所有輸入參數，包含必填欄位檢查、email 格式驗證、username 與 email 的唯一性驗證、以及角色有效性驗證。
  - Why: 在實際寫入資料庫前確保所有輸入合法，避免產生重複帳號或無效角色等不一致的資料狀態。
  - When: 系統需驗證建立用戶請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `username` 為必填，未提供時操作失敗（username is required）
  - `email` 為必填，未提供時操作失敗（email is required）
  - `password` 為必填，未提供時操作失敗（password is required）
  - `email` 必須為有效 email 格式，無效時操作失敗（invalid email format）
  - `username` 必須唯一，已存在時操作失敗（username already exists）
  - `email` 必須唯一，已存在時操作失敗（email already exists）
  - `roles` 若提供，每個角色必須為系統中已註冊的有效角色，無效時操作失敗（invalid role）
- 後置（狀態）:
  - 無

---

#### InsertUserRecord
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `username`, `email`, `password`, `name`（可選）, `first_name`（可選）, `last_name`（可選）, `nickname`（可選）, `url`（可選）, `description`（可選）, `locale`（可選）, `roles`（可選）, `slug`（可選）, `meta`（可選）
- **Description**:
  - What: 系統建立用戶記錄，設定密碼雜湊值、角色（預設 subscriber）、自動產生 slug（碰撞時加數字後綴）、自動設定 registered_date、以及處理可選的個人資料欄位與中繼資料。
  - Why: 這是建立用戶流程的核心寫入步驟，將參數持久化至資料庫，並確保預設值符合業務規範。
  - When: 系統需將用戶資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `id` 由系統自動產生
  - `password` 經雜湊後儲存，明文不保留
  - `roles` 未指定時預設為 `subscriber`
  - `slug` 未提供時自動從 `username` 產生
  - `slug` 碰撞時自動加數字後綴（如 `john` → `john-2`）
  - 提供自訂 `slug` 時使用指定值
  - `registered_date` 由系統自動設為當前時間
  - 可選欄位（`name`、`first_name`、`last_name`、`nickname`、`url`、`description`、`locale`）若提供則設定為指定值
  - `meta` 若提供則設定對應的自訂中繼資料

---

## Get User 領域服務

> 描述父層 `GetUser` Query 的內部系統流程（含 `/me` 端點），拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveUserAccess
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `target_user_id`, `requester_id`（nullable）, `requester_role`（nullable）, `is_me_endpoint`
- **Description**:
  - What: 系統根據目標用戶的已發布文章狀態、請求者身份與認證狀態，判定請求者是否有權存取該用戶資料。`/me` 端點需已認證；有已發布文章的用戶公開可讀；無已發布文章的用戶僅 Administrator 或用戶本人可見。
  - Why: 不同用戶對不同請求者有不同的可見性規則，需在回傳資料前先確認存取權限。
  - When: 系統需判定某請求者是否有權存取指定用戶的資料。

##### Rules
- 前置（狀態）:
  - 目標用戶必須存在，否則操作失敗（user not found）
  - 若為 `/me` 端點，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `/me` 端點等同查詢當前已認證用戶自身的資料
  - 有已發布文章的用戶，任何人（含未認證）皆可存取
  - 查詢自己的資料，任何已認證用戶皆可存取
  - 無已發布文章的用戶，僅 Administrator 可存取；其他角色視為資源不存在，操作失敗（user not found）

---

#### CheckGetUserContextPermissions
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `target_user_id`, `requester_id`（nullable）, `requester_role`（nullable）, `context`
- **Description**:
  - What: 系統驗證請求者是否有權使用指定的 context（view / edit / embed）。edit context 查看他人需 Administrator；查看自己任何已認證用戶皆可。
  - Why: edit context 回傳敏感欄位（email、roles、capabilities 等），需額外確認請求者具備足夠的權限。
  - When: 系統需驗證請求者對指定 context 的使用權限。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一
  - 若 `context` 為 `edit` 且目標用戶非請求者本人，`requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 若 `context` 為 `edit`，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
- 後置（狀態）:
  - 無

---

#### FilterUserResponseByContext
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `user_data`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 隱藏敏感資訊，edit 提供完整資料，embed 僅回傳嵌入所需的精簡欄位。
  - When: 系統需依照請求的 context 決定用戶回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `view` context 回傳欄位：`id`、`name`、`url`、`description`、`link`、`slug`、`avatar_urls`、`meta`
  - `view` context 不包含：`username`、`email`、`first_name`、`last_name`、`roles`、`registered_date`、`capabilities`、`extra_capabilities`、`locale`、`nickname`、`password`
  - `edit` context 回傳所有欄位：`id`、`username`、`name`、`first_name`、`last_name`、`email`、`url`、`description`、`link`、`locale`、`nickname`、`slug`、`registered_date`、`roles`、`capabilities`、`extra_capabilities`、`avatar_urls`、`meta`
  - `edit` context 不包含 `password`
  - `embed` context 回傳精簡欄位：`id`、`name`、`url`、`link`、`slug`、`avatar_urls`
  - `embed` context 不包含：`description`、`email`、`roles`、`meta`
  - `password` 欄位永遠不出現在任何回應中（僅寫入）
  - `/me` 端點預設回傳 edit context 等級的完整欄位

---

## List Users 領域服務

> 描述父層 `ListUsers` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveListUsersVisibility
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `requested_roles`（nullable）, `context`（nullable）
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，決定該請求者可查詢哪些用戶，並驗證 context 與角色篩選的使用權限。非 Administrator 僅能查看有已發布文章的用戶；Administrator 可查看所有用戶。
  - Why: 不同角色對用戶列表有不同的可見範圍，需在實際查詢前先確定允許的範圍，避免洩漏未授權的用戶資料。
  - When: 系統需決定某請求者在列表查詢中可見的用戶範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 若 `context` 為 `edit`，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 若 `context` 為 `edit`，`requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 若提供 `requested_roles` 篩選，`requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 後置（狀態）:
  - 未認證用戶或非 Administrator 的已認證用戶，僅可見有已發布文章的用戶
  - Administrator 可見所有用戶（含無已發布文章的用戶）

---

#### ApplyUserQueryFilters
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `visible_users`, `roles`（nullable）, `slug`（nullable）, `include`（nullable）, `exclude`（nullable）, `search`（nullable）, `has_published_posts`（nullable）
- **Description**:
  - What: 系統將各種查詢參數套用至用戶集合進行篩選，包含角色篩選（roles）、slug 篩選、ID 包含/排除（include/exclude）、全文搜尋（search）、已發布文章篩選（has_published_posts）。
  - Why: 列表查詢支援多種篩選維度，需逐一套用各查詢條件以縮小結果集，確保回傳的用戶符合所有指定條件。
  - When: 系統需對用戶集合套用多維度查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 指定 `roles` 時，結果僅包含具有指定角色的用戶（支援多角色篩選）
  - 指定 `slug` 時，結果僅包含指定 slug 的用戶
  - 指定 `include` 時，結果僅包含指定 ID 的用戶
  - 指定 `exclude` 時，結果排除指定 ID 的用戶
  - 指定 `search` 時，對 username、display_name、slug 進行搜尋（Administrator 額外搜尋 email）
  - 指定 `has_published_posts` 為 true 時，結果僅包含有已發布文章的用戶

---

#### BuildPaginatedUserResponse
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `user_ids`, `page`, `per_page`, `offset`, `orderby`, `order`, `context`
- **Description**:
  - What: 系統對用戶 ID 集合執行排序、分頁，並依 context（view / edit / embed）對每位用戶的回應欄位進行過濾。回應包含總筆數與總頁數資訊。
  - Why: 用戶列表需支援多種排序方式與分頁機制，並提供分頁導覽資訊。列表中每位用戶的欄位可見度依 context 決定。
  - When: 系統需對用戶 ID 集合進行排序、分頁組裝，並依 context 過濾各用戶的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - `orderby` 預設為 `name`，`order` 預設為 `asc`
  - 指定 `offset` 時，跳過前 N 筆後再依 `per_page` 取筆
  - `orderby` 為 `name` 時，依顯示名稱排序
  - `orderby` 為 `id` 時，依用戶 ID 排序
  - `orderby` 為 `slug` 時，依 slug 排序
  - `orderby` 為 `registered_date` 時，依註冊日期排序
  - `orderby` 為 `include` 時，結果依 `include` 陣列中的 ID 順序排列
  - `orderby` 為 `email` 時，依電子郵件地址排序
  - `orderby` 為 `url` 時，依個人網站 URL 排序
  - 回應應包含符合條件的用戶總筆數
  - 回應應包含總頁數（= ceil(total / per_page)）
  - `view` context：每位用戶回傳公開欄位（`id`、`name`、`url`、`description`、`link`、`slug`、`avatar_urls`、`meta`），不含 `email`、`roles`、`username`
  - `edit` context：每位用戶回傳所有欄位（含 `email`、`roles`、`username`、`registered_date`、`capabilities`）
  - `embed` context：每位用戶僅回傳精簡欄位（`id`、`name`、`url`、`link`、`slug`、`avatar_urls`）

---

## Update User 領域服務

> 描述父層 `UpdateUser` Command 的內部系統流程（含 `/me` 端點），拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdateUserPermissions
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `target_user_id`, `requester_id`, `requester_role`, `requested_roles`（nullable）, `is_me_endpoint`
- **Description**:
  - What: 系統驗證請求者是否具備更新指定用戶資料的權限。更新自己任何已認證用戶皆可；更新他人需 Administrator。變更角色需 Administrator。非 Administrator 不得變更自己的角色。
  - Why: 更新用戶前必須確保請求者具備相應權限，避免未授權操作修改用戶資料或提升自身權限。
  - When: UsersController 收到更新用戶的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 目標用戶（`target_user_id`）必須存在，否則操作失敗（user not found）
  - 若 `target_user_id` 不等於 `requester_id`（更新他人），`requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 若提供 `requested_roles`，`requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 非 Administrator 不得變更自己的角色，否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### ValidateUpdateUserInput
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `target_user_id`, `username`（nullable）, `email`（nullable）, `roles`（nullable）
- **Description**:
  - What: 系統驗證更新用戶請求的輸入參數。檢查 username 不可變更、email 格式與唯一性、角色有效性。
  - Why: 確保輸入資料的有效性，防止無效資料寫入系統。username 在建立後為不可變更的欄位。
  - When: 系統需驗證更新用戶請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 目標用戶必須存在，否則操作失敗（user not found）
- 前置（參數）:
  - `username` 為不可變更欄位，若提供則操作失敗（username cannot be changed）
  - `email` 若提供，必須為有效 email 格式
  - `email` 若提供，不得與其他用戶重複，否則操作失敗（email already exists）
  - `roles` 若提供，每個角色必須為系統中已註冊的有效角色，否則操作失敗（invalid role）
- 後置（狀態）:
  - 無

---

#### ApplyUserUpdate
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `target_user_id`, `name`（nullable）, `first_name`（nullable）, `last_name`（nullable）, `nickname`（nullable）, `email`（nullable）, `url`（nullable）, `description`（nullable）, `locale`（nullable）, `slug`（nullable）, `password`（nullable）, `roles`（nullable）, `meta`（nullable）
- **Description**:
  - What: 系統對用戶執行部分更新（Partial Update），僅更新請求中提供的欄位，未提供的欄位保持不變。密碼變更時以雜湊值儲存。角色變更時完全取代當前角色。
  - Why: 實現 PATCH/PUT 語義，讓請求者只需傳入要變更的欄位。`/me` 端點等同更新自身用戶資料。
  - When: 系統需對用戶主體欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 目標用戶必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 若提供 `password`，密碼經雜湊後儲存，明文不保留
  - 若提供 `roles`，用戶角色完全取代為指定值（非追加）
  - 若提供 `email`，用戶 email 更新為新值
  - 若提供 `slug`，用戶 slug 更新為指定值
  - 若提供 `meta`，用戶自訂中繼資料更新為指定值
  - 其他可更新欄位（`name`、`first_name`、`last_name`、`nickname`、`url`、`description`、`locale`）若提供則更新為指定值

---

## Delete User 領域服務

> 描述父層 `DeleteUser` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDeleteUserPermissions
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `target_user_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備刪除指定用戶的權限。僅 Administrator 可刪除用戶，且不可刪除自己。
  - Why: 刪除用戶為高風險操作，需嚴格限制為最高權限角色，並禁止自我刪除以避免系統失去所有管理者。
  - When: UsersController 收到刪除用戶的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 目標用戶（`target_user_id`）必須存在，否則操作失敗（user not found）
  - `target_user_id` 不得等於 `requester_id`（不可刪除自己），否則操作失敗（cannot delete self）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ForceDeleteUser
- **Actor**: UsersController
- **Aggregate**: User
- **參數**: `target_user_id`, `force`, `reassign`
- **Description**:
  - What: 系統永久刪除用戶（用戶不支援回收桶機制）。`force` 必須為 true。被刪除用戶的所有內容（文章、頁面等）轉移至 `reassign` 指定的用戶。清除用戶相關的中繼資料與 session。
  - Why: 提供永久移除用戶帳號的能力，同時確保被刪除用戶的內容不會遺失，透過 reassign 機制轉移 ownership。
  - When: 系統需永久刪除用戶帳號並轉移其內容。

##### Rules
- 前置（狀態）:
  - 目標用戶必須存在，否則操作失敗（user not found）
- 前置（參數）:
  - `force` 為必填且必須為 true，未提供或為 false 時操作失敗（force is required to delete a user）
  - `reassign` 為必填，未提供時操作失敗（reassign is required）
  - `reassign` 指定的用戶必須存在，否則操作失敗（reassign user not found）
  - `reassign` 不得指向被刪除用戶自身
- 後置（狀態）:
  - 用戶從系統中永久移除，無法復原
  - 被刪除用戶的所有內容（文章、頁面等）ownership 轉移至 `reassign` 指定的用戶
  - 用戶相關的中繼資料（user_meta）一併清除
  - 用戶的 session token 一併清除
  - 刪除後以相同 ID 查詢，視為資源不存在
  - 回傳 `deleted: true` 與 `previous`（被刪除用戶的資料快照）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckCreateUserPermissions | `users-create-user.feature` | POST `/wp/v2/users` |
| ValidateCreateUserInput | `users-create-user.feature` | POST `/wp/v2/users` |
| InsertUserRecord | `users-create-user.feature` | POST `/wp/v2/users` |
| ResolveUserAccess | `users-get-user.feature`, `users-get-current-user.feature` | GET `/wp/v2/users/{id}`, GET `/wp/v2/users/me` |
| CheckGetUserContextPermissions | `users-get-user.feature`, `users-get-current-user.feature` | GET `/wp/v2/users/{id}`, GET `/wp/v2/users/me` |
| FilterUserResponseByContext | `users-get-user.feature`, `users-get-current-user.feature` | GET `/wp/v2/users/{id}`, GET `/wp/v2/users/me` |
| ResolveListUsersVisibility | `users-list-users.feature` | GET `/wp/v2/users` |
| ApplyUserQueryFilters | `users-list-users.feature` | GET `/wp/v2/users` |
| BuildPaginatedUserResponse | `users-list-users.feature` | GET `/wp/v2/users` |
| CheckUpdateUserPermissions | `users-update-user.feature`, `users-update-current-user.feature` | PUT/PATCH `/wp/v2/users/{id}`, PUT/PATCH `/wp/v2/users/me` |
| ValidateUpdateUserInput | `users-update-user.feature`, `users-update-current-user.feature` | PUT/PATCH `/wp/v2/users/{id}`, PUT/PATCH `/wp/v2/users/me` |
| ApplyUserUpdate | `users-update-user.feature`, `users-update-current-user.feature` | PUT/PATCH `/wp/v2/users/{id}`, PUT/PATCH `/wp/v2/users/me` |
| CheckDeleteUserPermissions | `users-delete-user.feature` | DELETE `/wp/v2/users/{id}` |
| ForceDeleteUser | `users-delete-user.feature` | DELETE `/wp/v2/users/{id}` |
