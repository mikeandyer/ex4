# Event Storming: Widget Types Domain Services

> 本 ES 探索的是 Widget Types 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/widget-types/` 下各 `.feature` 檔案。

---

## Actors

- **WidgetTypesController** [系統]: Widget Types REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### WidgetType
> 已註冊的小工具類型定義，代表系統中可用的一種小工具。Widget Type 為唯讀資源，由系統啟動時註冊，不可透過 API 建立、修改或刪除。

| 屬性 | 說明 |
|------|------|
| `id` | 小工具類型唯一識別碼（如 `text`、`calendar`、`search`） |
| `name` | 顯示名稱（如 `Text`、`Calendar`、`Search`） |
| `description` | 描述文字，說明該小工具類型的用途 |
| `is_multi` | 是否支援多實例，布林值 |
| `classname` | CSS class 名稱，用於前端渲染樣式 |

---

## List Widget Types 領域服務

> 描述父層 `ListWidgetTypes` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckListWidgetTypesPermissions
- **Actor**: WidgetTypesController
- **Aggregate**: WidgetType
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢小工具類型列表的權限。僅 Administrator 可存取。
  - Why: 小工具類型管理屬於佈景主題選項的一部分，需限制為具備佈景主題管理能力的最高權限角色。
  - When: WidgetTypesController 收到列出小工具類型的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### FetchAllWidgetTypes
- **Actor**: WidgetTypesController
- **Aggregate**: WidgetType
- **參數**: `context`（可選，預設 `edit`）
- **Description**:
  - What: 系統取得所有已註冊的小工具類型列表。無分頁機制，一次回傳所有結果。依 context 參數控制回應欄位範圍。
  - Why: 讓控制器能回傳系統中所有可用的小工具類型資訊，供管理介面選擇與配置小工具使用。
  - When: 系統需取得所有已註冊小工具類型的清單。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 若提供，必須為 `edit` 或 `embed` 之一；預設為 `edit`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 不支援分頁，一律回傳所有已註冊的小工具類型
  - `edit` context 回傳完整欄位：`id`、`name`、`description`、`is_multi`、`classname`
  - `embed` context 僅回傳精簡欄位：`id`、`name`

---

## Get Widget Type 領域服務

> 描述父層 `GetWidgetType` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetWidgetTypePermissions
- **Actor**: WidgetTypesController
- **Aggregate**: WidgetType
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備取得單一小工具類型的權限。僅 Administrator 可存取。
  - Why: 與列表操作一致，小工具類型的讀取權限限制為 Administrator。
  - When: WidgetTypesController 收到取得單一小工具類型的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### FetchWidgetTypeById
- **Actor**: WidgetTypesController
- **Aggregate**: WidgetType
- **參數**: `widget_type_id`, `context`（可選，預設 `edit`）
- **Description**:
  - What: 系統透過 ID 從已註冊的小工具類型列表中查找指定的小工具類型。依 context 參數控制回應欄位範圍。
  - Why: 讓控制器能回傳特定小工具類型的詳細資訊，供管理介面查看小工具類型屬性。
  - When: 系統需取得指定 ID 的小工具類型資料。

##### Rules
- 前置（狀態）:
  - 指定的小工具類型（`widget_type_id`）必須為已註冊的小工具類型，否則操作失敗（widget type not found）
- 前置（參數）:
  - `widget_type_id` 為必填
  - `context` 若提供，必須為 `edit` 或 `embed` 之一；預設為 `edit`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `edit` context 回傳完整欄位：`id`、`name`、`description`、`is_multi`、`classname`
  - `embed` context 僅回傳精簡欄位：`id`、`name`

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckListWidgetTypesPermissions | `widget-types-list-widget-types.feature` | GET `/wp/v2/widget-types` |
| FetchAllWidgetTypes | `widget-types-list-widget-types.feature` | GET `/wp/v2/widget-types` |
| CheckGetWidgetTypePermissions | `widget-types-get-widget-type.feature` | GET `/wp/v2/widget-types/{id}` |
| FetchWidgetTypeById | `widget-types-get-widget-type.feature` | GET `/wp/v2/widget-types/{id}` |
