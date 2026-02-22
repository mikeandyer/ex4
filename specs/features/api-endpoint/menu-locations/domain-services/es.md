# Event Storming: Menu Locations Domain Services

> 本 ES 探索的是 Menu Locations 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/menu-locations/` 下各 `.feature` 檔案。

---

## Actors

- **MenuLocationsController** [系統]: Menu Locations REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。此端點為唯讀，不提供任何寫入操作。

---

## Aggregates

### MenuLocation
> 佈景主題已註冊的選單位置記錄。每筆記錄代表佈景主題定義的一個可放置導覽選單的區域。選單位置由佈景主題定義，無法透過 REST API 新增或刪除，僅能查詢。

| 屬性 | 說明 |
|------|------|
| `name` | 位置識別名稱（slug），由佈景主題定義，作為唯一識別碼 |
| `description` | 位置的可讀描述，由佈景主題定義 |
| `menu` | 已指派的導覽選單 ID；未指派時為 0 |

---

## List Menu Locations 領域服務

> 描述父層 `ListMenuLocations` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: MenuLocationsController
- **Aggregate**: MenuLocation
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢選單位置列表的權限。僅 Administrator 角色可執行此操作。
  - Why: 選單位置資訊涉及佈景主題配置，需限制為具備佈景主題管理能力的角色。
  - When: MenuLocationsController 收到列表選單位置的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### BuildMenuLocationList
- **Actor**: MenuLocationsController
- **Aggregate**: MenuLocation
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統取得佈景主題已註冊的所有選單位置，結合各位置的選單指派狀態，組裝為完整列表回傳。不支援分頁，一次回傳所有已註冊的位置。
  - Why: 讓控制器能回傳佈景主題支援的所有選單區域及其指派狀態，供前端管理介面使用。
  - When: 系統需取得所有已註冊的選單位置及其指派狀態。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 不支援分頁，一律回傳所有已註冊的選單位置
  - 若佈景主題未註冊任何選單位置，回傳空陣列
  - 每筆記錄包含 `name`、`description`、`menu` 欄位
  - 未指派選單的位置，`menu` 欄位回傳 0

---

## Get Menu Location 領域服務

> 描述父層 `GetMenuLocation` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetPermissions
- **Actor**: MenuLocationsController
- **Aggregate**: MenuLocation
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備取得單一選單位置的權限。僅 Administrator 角色可執行此操作。
  - Why: 選單位置資訊涉及佈景主題配置，需限制為具備佈景主題管理能力的角色。
  - When: MenuLocationsController 收到取得單一選單位置的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveMenuLocation
- **Actor**: MenuLocationsController
- **Aggregate**: MenuLocation
- **參數**: `requester_id`, `requester_role`, `location_name`
- **Description**:
  - What: 系統以位置識別名稱查詢指定的選單位置，回傳其完整資訊（包含名稱、描述、已指派的選單 ID）。
  - Why: 讓控制器能回傳特定選單位置的詳細設定與指派狀態。
  - When: 系統需取得指定選單位置的詳細資訊。

##### Rules
- 前置（狀態）:
  - `location_name` 必須存在於佈景主題已註冊的選單位置中，否則操作失敗（menu location not found）
- 前置（參數）:
  - `location_name` 為必填
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳欄位：`name`、`description`、`menu`
  - 若該位置尚未指派選單，`menu` 欄位回傳 0

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckListPermissions + BuildMenuLocationList | `menu-locations-list-menu-locations.feature` | GET `/wp/v2/menu-locations` |
| CheckGetPermissions + ResolveMenuLocation | `menu-locations-get-menu-location.feature` | GET `/wp/v2/menu-locations/{location}` |
