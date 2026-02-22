# Event Storming: Post Statuses Domain Services

> 本 ES 探索的是 Post Statuses 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/post-statuses/` 下各 `.feature` 檔案。

---

## Actors

- **PostStatusesController** [系統]: Post Statuses REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。本端點為唯讀（READ-ONLY），僅提供 List 和 Get 操作。

---

## Aggregates

### PostStatus

> 文章狀態定義，代表系統中已註冊的文章狀態類型。文章狀態為系統級設定，定義文章在不同生命週期階段的行為屬性。內建狀態包含 publish、draft、pending、private、future、trash。

| 屬性 | 說明 |
|------|------|
| `slug` | 文章狀態的唯一識別碼（如 `publish`、`draft`、`pending`） |
| `name` | 文章狀態的顯示名稱（如 `Published`、`Draft`、`Pending`） |
| `public` | 是否為公開狀態（`true` 表示任何人可見，`false` 表示需具備編輯權限） |
| `queryable` | 是否可透過查詢篩選 |
| `date_floating` | 日期是否為浮動（`true` 表示日期隨發布時間自動調整，如 draft 和 pending） |
| `private` | 是否為私密狀態（僅 edit context 回傳） |
| `protected` | 是否為受保護狀態（僅 edit context 回傳） |
| `show_in_list` | 是否在列表介面中顯示（僅 edit context 回傳） |

---

## List Post Statuses 領域服務

> 描述父層 `ListPostStatuses` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### ResolveStatusListVisibility
- **Actor**: PostStatusesController
- **Aggregate**: PostStatus
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，決定該請求者可見的文章狀態範圍，並驗證 `context` 參數的使用權限。未認證用戶僅可見公開狀態（publish），具備編輯文章能力的已認證用戶可見所有非內部狀態。
  - Why: 文章狀態列表的可見範圍依據請求者權限動態過濾，而非簡單的允許/拒絕。不同角色能看到不同數量的狀態，需在查詢前決定可見範圍。
  - When: 系統需決定某用戶在列表查詢中可見的文章狀態範圍。

##### Rules
- 前置（狀態）:
  - 無（view context 下未認證用戶也可查詢，僅回傳公開狀態）
- 前置（參數）:
  - 若 `context` 為 `edit`，用戶必須已認證且具備編輯文章的能力，否則操作失敗（authentication required）
- 後置（狀態）:
  - 未認證用戶的可見狀態僅包含 `public=true` 的狀態（即 `publish`）
  - Contributor 以上（具備編輯文章能力）的可見狀態包含所有非內部狀態（publish、draft、pending、private、future、trash）
  - Author 以上可見所有非內部狀態
  - Editor 以上可見所有非內部狀態
  - Administrator 可見所有非內部狀態
  - 內部狀態（`internal=true`，如 `auto-draft`）在所有情況下均不可見

---

#### BuildStatusListResponse
- **Actor**: PostStatusesController
- **Aggregate**: PostStatus
- **參數**: `visible_statuses`, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統將可見的文章狀態集合組裝為回應，以 slug 為 key 的物件格式回傳（非陣列），並依 `context` 過濾每個狀態的回傳欄位。
  - Why: 文章狀態列表的回傳格式為以 slug 為 key 的物件（而非陣列），且不同 context 需要不同的欄位範圍。
  - When: 系統需將文章狀態集合組裝為最終回應。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 若提供，必須為 `view` 或 `edit`（Post Statuses 不支援 `embed` context）
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳格式為以 slug 為 key 的 JSON 物件，非陣列
  - `view` context 回傳欄位：`name`、`slug`、`public`、`queryable`、`date_floating`
  - `edit` context 回傳所有欄位：`name`、`slug`、`public`、`queryable`、`date_floating`、`private`、`protected`、`show_in_list`
  - 內建狀態屬性值：
    - `publish`：`public=true`、`queryable=true`、`date_floating=false`
    - `draft`：`public=false`、`queryable=false`、`date_floating=true`
    - `pending`：`public=false`、`queryable=false`、`date_floating=true`
    - `private`：`public=false`、`queryable=false`、`date_floating=false`
    - `future`：`public=false`、`queryable=false`、`date_floating=false`
    - `trash`：`public=false`、`queryable=false`、`date_floating=false`

---

## Get Post Status 領域服務

> 描述父層 `GetPostStatus` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### ResolveStatusAccessPermission
- **Actor**: PostStatusesController
- **Aggregate**: PostStatus
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `status_slug`, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統驗證請求者是否有權存取指定的文章狀態，並驗證 context 使用權限。公開狀態（`public=true`）任何人可存取，非公開狀態需具備編輯文章的能力。
  - Why: 不同狀態有不同的可見性規則，公開狀態對所有人開放，非公開狀態需要足夠的權限才能存取。
  - When: 系統需判定某用戶是否有權存取指定的文章狀態。

##### Rules
- 前置（狀態）:
  - 指定的文章狀態（`status_slug`）必須為已註冊的非內部狀態，否則操作失敗（status not found）
  - 若狀態為非公開（`public=false`），`requester_id` 必須為已認證用戶且具備編輯文章的能力，否則操作失敗（authentication required）
  - 若 `context` 為 `edit`，`requester_id` 必須為已認證用戶且具備編輯文章的能力，否則操作失敗（authentication required 或 permission denied）
- 前置（參數）:
  - `status_slug` 不得為空，否則操作失敗（status not found）
- 後置（狀態）:
  - 無

---

#### FilterStatusByContext
- **Actor**: PostStatusesController
- **Aggregate**: PostStatus
- **參數**: `status_data`, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統根據 `context` 參數過濾單一文章狀態的回傳欄位。
  - Why: 不同 context 需要不同的欄位範圍，view 回傳基本屬性，edit 回傳含 private/protected/show_in_list 的完整屬性。
  - When: 系統需依 context 過濾單一文章狀態的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 若提供，必須為 `view` 或 `edit`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `view` context 回傳欄位：`name`、`slug`、`public`、`queryable`、`date_floating`
  - `view` context 不包含 `private`、`protected`、`show_in_list`
  - `edit` context 回傳所有欄位：`name`、`slug`、`public`、`queryable`、`date_floating`、`private`、`protected`、`show_in_list`

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| ResolveStatusListVisibility, BuildStatusListResponse | `post-statuses-list-post-statuses.feature` | GET `/wp/v2/statuses` |
| ResolveStatusAccessPermission, FilterStatusByContext | `post-statuses-get-post-status.feature` | GET `/wp/v2/statuses/{status}` |
