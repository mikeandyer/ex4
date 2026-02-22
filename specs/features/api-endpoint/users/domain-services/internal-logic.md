> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 用戶管理 (Users) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-users-controller.php`

## 1. 權限模型

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 列出用戶（公開） | 僅已發布作者 | 僅已發布作者 | 僅已發布作者 | 僅已發布作者 | 所有用戶 |
| 依 roles 篩選列表 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 依 email 排序 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 依 registered_date 排序 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| edit context（自己） | 允許 | 允許 | 允許 | 允許 | 允許 |
| edit context（他人） | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 查看無已發布文章的用戶 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 建立用戶 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 更新自己 | 允許 | 允許 | 允許 | 允許 | 允許 |
| 更新他人 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 變更角色 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 刪除用戶 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |

核心能力對應：

- **list_users** — Administrator 擁有（Editor 在某些設定下也有），控制列出所有用戶、角色篩選、edit context 列表。
- **create_users** — 僅 Administrator，控制建立用戶。
- **edit_users / edit_user** — 僅 Administrator，控制編輯他人。所有已認證用戶可編輯自己。
- **delete_users** — 僅 Administrator，控制刪除用戶。
- **promote_user** — 僅 Administrator，控制角色變更。

## 2. 各操作內部邏輯

### 2.1 CreateUser 建立用戶

#### 權限檢查

1. 必須已認證。
2. 需具備 `create_users` 能力（僅 Administrator）。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| username | 必填。透過 `validate_username()` 驗證合法性。不得為空、不得在 `illegal_user_logins` 列表中、必須唯一。 |
| email | 必填。需為有效 email 格式（`is_email()`）。必須唯一。 |
| password | 必填。不得包含反斜線（`\`）。 |
| roles | 可選。每個角色必須是系統中已註冊的有效角色，否則回傳 400。 |
| slug | 可選。若未提供，自動從 username 產生。 |

#### 商業邏輯

1. 預設角色：若未指定 `roles`，使用站台預設角色 `subscriber`。
2. Slug 產生：從 `username` 使用 `sanitize_title()` 產生。若 slug 已存在，自動加數字後綴（`john` → `john-2` → `john-3`）。
3. 所有可設定欄位：`name`、`first_name`、`last_name`、`nickname`、`url`、`description`、`locale`、`meta`。
4. `registered_date` 由伺服器自動設定為當前時間。
5. 成功回傳 **201 Created**。

#### 副作用

- 觸發 `user_register` action。
- 觸發 `wp_create_user` 相關 hook。
- 密碼經 `wp_hash_password()` 雜湊後儲存。

---

### 2.2 GetUser 取得單一用戶

#### 權限檢查

1. 有已發布文章的用戶 → 公開可讀，無需認證。
2. 無已發布文章的用戶 → 需具備 `list_users` 能力（Administrator）。
3. 查看自己的資料 → 任何已認證用戶。
4. `context=edit`（查看他人）→ 需具備 `edit_user` 能力（Administrator）。
5. `context=edit`（查看自己）→ 任何已認證用戶。
6. `/me` 端點 → 必須已認證。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| id | 必填（或使用 `me`）。用戶必須存在，否則回傳 404。 |
| context | 可選。`view`（預設）/ `edit` / `embed`。 |

#### 商業邏輯

- `/me` 端點等同 `GET /wp/v2/users/{current_user_id}`。
- 無已發布文章的用戶對非 Administrator 顯示為「不存在」（404）。
- 根據 `context` 參數決定回傳欄位範圍（見第 3 節）。
- `avatar_urls` 物件包含三種尺寸：24、48、96 像素，使用 Gravatar 服務。

#### 副作用

- 無。

---

### 2.3 ListUsers 用戶列表

#### 權限檢查

1. 未認證 / 非 Administrator：僅回傳有已發布文章的用戶。
2. 具備 `list_users`（Administrator）：可查看所有用戶。
3. `roles` 篩選：需具備 `list_users`。
4. `context=edit`：需具備 `list_users`。
5. 依 `email` 排序：需具備 `list_users`。
6. 依 `registered_date` 排序：需具備 `list_users`。

#### 輸入驗證

| 參數 | 驗證規則 |
|------|---------|
| per_page | 1 ~ 100，預設 10。超過 100 回傳 400。 |
| page | >= 1，預設 1。 |
| offset | >= 0，可選。 |
| orderby | `id` / `include` / `name` / `registered_date` / `slug` / `include_slugs` / `email` / `url`，預設 `name`。 |
| order | `asc`（預設）/ `desc`。 |
| roles | 角色字串或陣列。 |
| slug | slug 陣列。 |
| include / exclude | 用戶 ID 陣列。 |
| search | 搜尋關鍵字。 |
| has_published_posts | 布林值或文章類型陣列。 |
| capabilities | 能力字串陣列（需 Administrator）。 |

#### 商業邏輯

- 預設排序：依 `name` 升序。
- 搜尋範圍（非 Administrator）：限制在 `ID`、`user_login`、`user_nicename`、`display_name`。
- 搜尋範圍（Administrator）：額外加上 `user_email`。
- 回應 Header：`X-WP-Total`（總筆數）、`X-WP-TotalPages`（總頁數）。
- `orderby=include` 時，按 `include` 參數中的 ID 順序排列。

#### 副作用

- 無。

---

### 2.4 UpdateUser 更新用戶

#### 權限檢查

1. 必須已認證。
2. 更新自己：任何已認證用戶。
3. 更新他人：需具備 `edit_user` 能力（Administrator）。
4. 變更角色：需具備 `promote_user` 能力（Administrator）。
5. 非 Administrator 嘗試變更自己的角色 → 拒絕。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| id | 必填（或使用 `/me` 端點）。用戶必須存在，否則回傳 404。 |
| username | **不可變更**。若提供，回傳 400。 |
| email | 可選。需為有效 email 格式，不可與其他用戶重複。 |
| slug | 可選。不可與其他用戶重複。 |
| roles | 可選。每個角色必須是系統中已註冊的有效角色。 |
| password | 可選。不得包含反斜線。 |

#### 商業邏輯

- 可更新欄位：`name`、`first_name`、`last_name`、`nickname`、`description`、`url`、`locale`、`email`、`password`、`slug`、`roles`、`meta`。
- `/me` 端點支援自我更新（等同 `PUT /wp/v2/users/{current_user_id}`）。
- 角色變更使用 `WP_User::set_role()`，會完全替換當前角色。
- `username` 在建立後即為不可變更（immutable）。

#### 副作用

- 觸發 `profile_update` action。
- 若變更密碼，觸發 `after_password_reset` action。
- 若變更角色，觸發 `set_user_role` action。

---

### 2.5 DeleteUser 刪除用戶

#### 權限檢查

1. 必須已認證。
2. 需具備 `delete_users` 能力（僅 Administrator）。
3. 不可刪除自己。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| id | 必填。用戶必須存在，否則回傳 404。 |
| force | 必填。必須為 `true`（用戶不支援回收桶機制）。 |
| reassign | 必填。必須為有效的、存在的、不同於被刪除用戶的用戶 ID。 |

#### 商業邏輯

- 用戶不支援回收桶（trash），僅支援永久刪除。
- `force=true` 為必填。未提供或 `force=false` 回傳 400。
- `reassign` 為必填。被刪除用戶的所有內容（文章、頁面等）將轉移給 `reassign` 指定的用戶。
- **Multisite 環境**：回傳 **501 Not Implemented**（需使用 Multisite 專用端點）。

#### 副作用

- 觸發 `delete_user` action。
- 觸發 `deleted_user` action。
- 被刪除用戶的所有內容 ownership 轉移至 `reassign` 用戶。
- 清除用戶相關的 `user_meta`。
- 清除用戶的 session token。

## 3. 回應格式

### 各 Context 包含欄位

| 欄位 | view | edit | embed |
|------|:----:|:----:|:-----:|
| id | V | V | V |
| username | - | V | - |
| name | V | V | V |
| first_name | - | V | - |
| last_name | - | V | - |
| email | - | V | - |
| url | V | V | V |
| description | V | V | - |
| link | V | V | V |
| locale | - | V | - |
| nickname | - | V | - |
| slug | V | V | V |
| registered_date | - | V | - |
| roles | - | V | - |
| password | - | - | - |
| capabilities | - | V | - |
| extra_capabilities | - | V | - |
| avatar_urls | V | V | V |
| meta | V | V | - |

- `password` 欄位永遠不會出現在任何回應中（僅寫入）。

### 刪除操作回應

- 回傳 `{ "deleted": true, "previous": { ...用戶物件 } }`。

## 4. 與 Feature 規格的差異

| 項目 | WordPress Core 行為 | Feature 規格覆蓋狀況 |
|------|-------------------|-------------------|
| `validate_username()` 驗證 | 檢查使用者名稱合法性（特殊字元、保留字等） | **未覆蓋**（僅測試唯一性，未測試非法字元） |
| `illegal_user_logins` 過濾 | 某些 username 被系統保留禁止使用 | **未覆蓋** |
| 密碼不得包含反斜線 | `\` 字元會在驗證時被拒絕 | **未覆蓋** |
| Multisite 環境刪除回傳 501 | 在 Multisite 中刪除用戶回傳 501 Not Implemented | **未覆蓋** |
| 非 Administrator 搜尋範圍限制 | 非 Admin 搜尋不包含 email | **未覆蓋**（搜尋僅以 Admin 角色測試） |
| 依 email 排序需 list_users | 需 Administrator 權限 | **未覆蓋**（排序測試全部使用 Admin 角色） |
| 依 registered_date 排序需 list_users | 需 Administrator 權限 | **未覆蓋**（排序測試全部使用 Admin 角色） |
| `include_slugs` 排序方式 | `orderby=include_slugs` 按 slug 陣列順序排列 | **未覆蓋** |
| `capabilities` 篩選參數 | 可依能力篩選用戶（需 Administrator） | **未覆蓋** |
| `offset` 與 `page` 互動 | `offset` 會覆蓋 `page` 的計算 | 已覆蓋（有 offset 測試案例） |
| 自己刪除自己 | 回傳禁止操作 | 已覆蓋 |
| `/me` 端點 PUT 更新 | 等同 `PUT /wp/v2/users/{id}` | 已覆蓋 |
| `reassign` 指向不存在的用戶 | 回傳 400 | 已覆蓋 |
| Slug 唯一性衝突時的更新行為 | 更新 slug 為已存在的值應失敗 | **未覆蓋** |
| `meta` 欄位在 view context 回傳 | WordPress Core 在 view 和 edit 都回傳 meta | 已覆蓋（view context 測試包含公開欄位） |
