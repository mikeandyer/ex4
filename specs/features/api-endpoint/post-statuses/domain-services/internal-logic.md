> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 文章狀態 (Post Statuses) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-post-statuses-controller.php`

## 1. 權限模型

Post Statuses 端點為**唯讀**（READ-ONLY），僅提供 List 和 Get 操作。權限模型的特殊之處在於：**回傳的內容會依據用戶權限動態過濾**，而非簡單的允許/拒絕。

| 操作 | 條件 | 可見狀態 |
|------|------|---------|
| List（未認證） | 無 | 僅 `public=true` 的狀態（`publish`） |
| List（已認證，有 `edit_posts`） | `edit_posts` 能力 | 所有狀態（publish, draft, pending, private, future, trash） |
| List（edit context） | `edit_posts` 能力 | 所有狀態，含額外 edit 欄位 |
| Get（公開狀態） | 無 | `publish` |
| Get（非公開狀態） | `edit_posts` 能力 | draft, pending, private, future, trash |
| Get（edit context） | `edit_posts` 能力 | 含額外 edit 欄位 |

## 2. 各操作內部邏輯

### 2.1 List（文章狀態列表）

#### 權限檢查
- `view` context：公開可存取，但**回傳內容依權限過濾**
- `edit` context：需具備 `edit_posts` 能力。未認證或權限不足回傳 `403`
- 權限檢查不是一刀切的允許/拒絕，而是影響可見的狀態數量

#### 輸入驗證
- `context`：`view`（預設）/ `edit`

#### 商業邏輯
1. 呼叫 `get_post_stati()`，取得所有已註冊的文章狀態
2. 過濾邏輯：
   - 遍歷每個狀態，檢查 `$status->internal` 是否為 `true`（內部狀態跳過）
   - 對每個狀態呼叫 `check_read_permission()`：
     - 若 `$status->public === true`：所有人可見
     - 若 `$status->public === false`：需具備 `edit_posts` 能力
   - 未通過權限檢查的狀態直接從結果中移除（不回傳 403）
3. **回傳格式為 JSON 物件**（以 slug 為 key），**不是陣列**：
   ```json
   {
     "publish": { "name": "Published", ... },
     "draft": { "name": "Draft", ... }
   }
   ```
4. 內建文章狀態：

   | slug | name | public | queryable | date_floating |
   |------|------|--------|-----------|--------------|
   | publish | Published | true | true | false |
   | future | Scheduled | false | false | false |
   | draft | Draft | false | false | true |
   | pending | Pending | false | false | true |
   | private | Private | false | false | false |
   | trash | Trash | false | false | false |

#### 副作用
- 無

### 2.2 Get（取得單一文章狀態）

#### 權限檢查
- 公開狀態（`public=true`，即 `publish`）：任何人可存取
- 非公開狀態（`public=false`）：需具備 `edit_posts` 能力。未認證或權限不足回傳 `403`
- `edit` context：需具備 `edit_posts` 能力

#### 輸入驗證
- status slug：必須為已註冊的文章狀態。不存在回傳 `rest_status_invalid`（404）
- 內部狀態（`internal=true`）也視為不存在，回傳 404

#### 商業邏輯
1. 透過 `get_post_status_object()` 取得狀態物件
2. 檢查 `internal` 屬性，內部狀態不可見
3. 呼叫 `check_read_permission()` 驗證用戶對該狀態的存取權限
4. 依據 `context` 參數過濾回傳欄位

#### 副作用
- 無

## 3. 回應格式

### Context 欄位對照

| 欄位 | view | edit |
|------|------|------|
| name | v | v |
| slug | v | v |
| public | v | v |
| queryable | v | v |
| date_floating | v | v |
| private | | v |
| protected | | v |
| show_in_list | | v |

> 注意：Post Statuses 不支援 `embed` context。

### List 回應格式

回傳為 **JSON 物件**（以 slug 為 key），非陣列：

```json
{
  "publish": {
    "name": "Published",
    "slug": "publish",
    "public": true,
    "queryable": true,
    "date_floating": false
  },
  "draft": {
    "name": "Draft",
    "slug": "draft",
    "public": false,
    "queryable": false,
    "date_floating": true
  }
}
```

### 各內建狀態的完整屬性

| slug | public | queryable | date_floating | private | protected | show_in_list |
|------|--------|-----------|--------------|---------|-----------|-------------|
| publish | true | true | false | false | false | true |
| future | false | false | false | false | true | true |
| draft | false | false | true | false | true | true |
| pending | false | false | true | false | true | true |
| private | false | false | false | true | false | false |
| trash | false | false | false | false | true | false |

## 4. 與 Feature 規格的差異

### 4.1 Feature 未涵蓋的內部邏輯

| 項目 | WordPress 內部行為 | Feature 現況 |
|------|-------------------|-------------|
| `internal` 狀態過濾 | `internal=true` 的狀態（如 `auto-draft`）在 API 中完全不可見，回傳 404 | 未測試 internal 狀態被隱藏的行為 |
| Subscriber 可見範圍 | Subscriber 不具備 `edit_posts`，僅可見 `publish` | 未明確測試 Subscriber 的可見範圍 |
| Author/Contributor 差異 | Author 具備 `edit_posts`（自己的），Contributor 具備 `edit_posts`（自己的草稿），兩者可見範圍可能略有差異 | Feature 測試了 Author 和 Contributor，但未精確驗證可見狀態的完整列表 |
| `private` 狀態屬性 | `private` 狀態的 `private=true`，其餘皆 `false` | 未驗證 edit context 下各狀態的 `private`/`protected`/`show_in_list` 具體值 |
| 自訂文章狀態 | 外掛可註冊自訂狀態，API 會依據 `public`/`internal` 屬性決定可見性 | 未測試自訂狀態場景 |
| Get 非公開狀態權限 | 未認證用戶嘗試 Get 非公開狀態（如 `draft`）回傳 `403`，而非 `404` | 未測試此場景 |

### 4.2 Feature 已涵蓋且與內部邏輯一致

- 未認證用戶僅可見 `publish` 狀態
- Editor 可查看所有狀態（publish, draft, pending, private, future, trash）
- Administrator 可查看所有狀態
- Author 和 Contributor 可查看部分非公開狀態
- 回傳格式為以 slug 為 key 的物件（非陣列）
- view context 不含 `private`、`protected`、`show_in_list` 欄位
- edit context 包含所有欄位
- edit context 需認證
- `date_floating` 屬性：draft 和 pending 為 `true`，其餘為 `false`
- 各狀態的 `public`、`queryable`、`date_floating` 值正確
