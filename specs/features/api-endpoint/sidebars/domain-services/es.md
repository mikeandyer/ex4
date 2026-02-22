# Event Storming: Sidebars Domain Services

> 本 ES 探索的是 Sidebars 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/sidebars/` 下各 `.feature` 檔案。

---

## Actors

- **SidebarsController** [系統]: Sidebars REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Sidebar
> 側邊欄（小工具區域）記錄，由佈景主題註冊。每個 Sidebar 代表網站上一個可放置小工具（Widget）的區域。Sidebar 本身的定義（id、name、description 等）由佈景主題決定，不可透過 API 建立或刪除；API 僅能更新其包含的 Widget 列表。

| 屬性 | 說明 |
|------|------|
| `id` | 側邊欄唯一識別碼（如 `sidebar-1`），由佈景主題註冊時決定 |
| `name` | 顯示名稱 |
| `description` | 描述文字 |
| `class` | CSS class 名稱 |
| `before_widget` | Widget 前置 HTML 模板 |
| `after_widget` | Widget 後置 HTML 模板 |
| `before_title` | 標題前置 HTML 模板 |
| `after_title` | 標題後置 HTML 模板 |
| `status` | 狀態：`active`（有 widget）或 `inactive`（無 widget），由 widget 列表自動推導 |
| `widgets` | 所含 widget ID 陣列，決定此側邊欄內的小工具及其排列順序 |

---

## List Sidebars 領域服務

> 描述父層 `ListSidebars` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckSidebarListPermissions
- **Actor**: SidebarsController
- **Aggregate**: Sidebar
- **參數**: requester_id, requester_role
- **Description**:
  - What: 系統驗證請求者是否具備查詢側邊欄列表的權限。僅 Administrator 角色可存取。
  - Why: 側邊欄配置屬於佈景主題管理的一部分，需限制僅最高權限管理者可查看。
  - When: SidebarsController 收到列出側邊欄的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### RetrieveAllSidebars
- **Actor**: SidebarsController
- **Aggregate**: Sidebar
- **參數**: requester_id, requester_role, context
- **Description**:
  - What: 系統取得所有已註冊的側邊欄，依 context 參數控制回應欄位範圍。無分頁機制，一次回傳所有結果。
  - Why: 讓控制器能回傳網站所有可用的小工具區域清單，供管理介面展示。
  - When: 系統需列出所有已註冊的側邊欄。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 若提供，必須為 `view`、`edit`、`embed` 其中之一；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 不支援分頁，一律回傳所有已註冊的側邊欄
  - 若無已註冊側邊欄，回傳空陣列
  - `view` / `edit` context 回傳完整欄位：`id`、`name`、`description`、`class`、`before_widget`、`after_widget`、`before_title`、`after_title`、`status`、`widgets`
  - `embed` context 僅回傳精簡欄位：`id`、`name`

---

## Get Sidebar 領域服務

> 描述父層 `GetSidebar` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckSidebarReadPermissions
- **Actor**: SidebarsController
- **Aggregate**: Sidebar
- **參數**: requester_id, requester_role, sidebar_id
- **Description**:
  - What: 系統驗證請求者是否具備讀取指定側邊欄的權限，並確認該側邊欄存在。僅 Administrator 角色可存取。
  - Why: 需確保請求者具備適當權限，且目標側邊欄確實存在，避免回傳錯誤資料。
  - When: SidebarsController 收到讀取單一側邊欄的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 指定的側邊欄（`sidebar_id`）必須存在於已註冊的側邊欄中，否則操作失敗（sidebar not found）
- 前置（參數）:
  - `sidebar_id` 為必填
- 後置（狀態）:
  - 無

---

#### RetrieveSidebar
- **Actor**: SidebarsController
- **Aggregate**: Sidebar
- **參數**: sidebar_id, context
- **Description**:
  - What: 系統取得指定側邊欄的完整資訊，包含其所含的 widgets 陣列，並依 context 參數控制回應欄位範圍。
  - Why: 讓控制器能回傳特定側邊欄的詳細配置，包含小工具列表。
  - When: 系統需讀取特定側邊欄的詳細資訊。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 若提供，必須為 `view`、`edit`、`embed` 其中之一；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `view` / `edit` context 回傳完整欄位：`id`、`name`、`description`、`class`、`before_widget`、`after_widget`、`before_title`、`after_title`、`status`、`widgets`
  - `embed` context 僅回傳精簡欄位：`id`、`name`
  - `status` 由 widgets 列表自動推導：有 widget 為 `active`，無 widget 為 `inactive`

---

## Update Sidebar 領域服務

> 描述父層 `UpdateSidebar` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckSidebarUpdatePermissions
- **Actor**: SidebarsController
- **Aggregate**: Sidebar
- **參數**: requester_id, requester_role, sidebar_id
- **Description**:
  - What: 系統驗證請求者是否具備更新指定側邊欄的權限，並確認該側邊欄存在。僅 Administrator 角色可更新。
  - Why: 側邊欄的小工具配置屬於佈景主題管理，需確保僅最高權限管理者可修改配置。
  - When: SidebarsController 收到更新側邊欄的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 指定的側邊欄（`sidebar_id`）必須存在於已註冊的側邊欄中，否則操作失敗（sidebar not found）
- 前置（參數）:
  - `sidebar_id` 為必填
- 後置（狀態）:
  - 無

---

#### UpdateSidebarWidgets
- **Actor**: SidebarsController
- **Aggregate**: Sidebar
- **參數**: sidebar_id, widgets
- **Description**:
  - What: 系統更新指定側邊欄的小工具列表與順序。指定的 widgets 會按新陣列的順序設定排列。空陣列表示移除所有 widget。一個 widget 只能存在於一個 sidebar 中，因此指定的 widgets 會從其他 sidebar 中移除。
  - Why: 讓管理者能重新排列或指派小工具到特定側邊欄，控制前台顯示的小工具配置。
  - When: 系統需更新側邊欄的小工具配置。

##### Rules
- 前置（狀態）:
  - 側邊欄必須存在
- 前置（參數）:
  - `widgets` 為選填，字串陣列，每個元素為 widget ID
- 後置（狀態）:
  - 指定的 widgets 按新陣列的順序設定排列
  - 空陣列 `[]` 表示移除所有 widget
  - 一個 widget 只能存在於一個 sidebar，從其他 sidebar 移入時會自動從原 sidebar 移除
  - 原本在此 sidebar 中但未出現在新 widgets 陣列中的 widget 會被移至停用區
  - 更新一個 sidebar 不影響其他未涉及的 sidebar

---

#### ResolveSidebarStatus
- **Actor**: SidebarsController
- **Aggregate**: Sidebar
- **參數**: sidebar_id
- **Description**:
  - What: 系統根據更新後的 widget 列表重新推導側邊欄的 status 欄位，並回傳更新後的完整側邊欄資訊。
  - Why: status 欄位由 widget 列表推導而來（有 widget 為 active，無 widget 為 inactive），更新 widget 後需重新計算。
  - When: 系統需在更新 widget 後重新推導側邊欄的 status 並組裝回應。

##### Rules
- 前置（狀態）:
  - 側邊欄必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `status` 為 `active` 若 widgets 陣列不為空
  - `status` 為 `inactive` 若 widgets 陣列為空
  - 回傳更新後的完整側邊欄資訊：`id`、`name`、`description`、`status`、`widgets` 等

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckSidebarListPermissions | `sidebars-list-sidebars.feature` | GET `/wp/v2/sidebars` |
| RetrieveAllSidebars | `sidebars-list-sidebars.feature` | GET `/wp/v2/sidebars` |
| CheckSidebarReadPermissions | `sidebars-get-sidebar.feature` | GET `/wp/v2/sidebars/{id}` |
| RetrieveSidebar | `sidebars-get-sidebar.feature` | GET `/wp/v2/sidebars/{id}` |
| CheckSidebarUpdatePermissions | `sidebars-update-sidebar.feature` | POST/PUT/PATCH `/wp/v2/sidebars/{id}` |
| UpdateSidebarWidgets | `sidebars-update-sidebar.feature` | POST/PUT/PATCH `/wp/v2/sidebars/{id}` |
| ResolveSidebarStatus | `sidebars-update-sidebar.feature` | POST/PUT/PATCH `/wp/v2/sidebars/{id}` |
