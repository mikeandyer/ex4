> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 區塊類型 (Block Types) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-block-types-controller.php`

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `edit_posts` | Contributor+ | 查詢區塊類型列表與詳情 |

> **關鍵**：此端點為唯讀。`permissions_check` 方法檢查 `edit_posts` 能力，因此 Contributor 以上均可存取。Subscriber 無此能力，回傳 403。

## 2. 各操作內部邏輯

### 2.1 ListBlockTypes（列出所有區塊類型）

#### 權限檢查
- 呼叫 `current_user_can('edit_posts')`
- 未認證 → 401 `rest_block_type_cannot_view`
- Subscriber → 403 `rest_block_type_cannot_view`

#### 輸入驗證
- `context`：可選，`view`（預設）、`edit`、`embed`
- `namespace`：可選，依命名空間篩選（如 `core`）

#### 商業邏輯
1. 呼叫 `WP_Block_Type_Registry::get_instance()->get_all_registered()` 取得所有已註冊區塊類型
2. 若提供 `namespace` 參數，僅回傳該命名空間下的區塊類型
3. 對每個區塊類型呼叫 `prepare_item_for_response()` 進行序列化
4. 不支援分頁（一次回傳全部）

#### 副作用
- 無（唯讀操作）

### 2.2 GetBlockType（取得單一區塊類型，依 namespace/name）

#### 權限檢查
- 同 ListBlockTypes

#### 輸入驗證
- `namespace`：路徑參數（如 `core`），必填
- `name`：路徑參數（如 `paragraph`），與 namespace 組合為 `core/paragraph`
- `context`：可選，`view`（預設）、`edit`、`embed`

#### 商業邏輯
1. 呼叫 `WP_Block_Type_Registry::get_instance()->get_registered($block_name)` 查詢
2. 若區塊類型不存在 → 404 `rest_block_type_invalid`
3. 回傳區塊類型的完整屬性

#### 副作用
- 無（唯讀操作）

### 2.3 GetBlockTypesByNamespace（依命名空間取得區塊類型）

#### 權限檢查
- 同 ListBlockTypes

#### 輸入驗證
- `namespace`：路徑參數，必填

#### 商業邏輯
1. 遍歷所有已註冊區塊類型，篩選匹配命名空間者
2. 若命名空間下無任何區塊 → 回傳空陣列（非 404）

#### 副作用
- 無（唯讀操作）

## 3. 回應格式

### Context: view（預設）
```json
{
  "api_version": 3,
  "name": "core/paragraph",
  "title": "Paragraph",
  "description": "Start with the building block of all narrative.",
  "icon": "editor-paragraph",
  "category": "text",
  "keywords": ["text", "paragraph"],
  "parent": null,
  "ancestor": null,
  "allowed_blocks": null,
  "provides_context": {},
  "uses_context": [],
  "selectors": {},
  "supports": {
    "color": {"link": true, "gradients": true},
    "typography": {"fontSize": true, "lineHeight": true}
  },
  "styles": [],
  "textdomain": "default",
  "attributes": {
    "content": {"type": "rich-text", "source": "rich-text"},
    "dropCap": {"type": "boolean", "default": false}
  },
  "example": {},
  "editor_script_handles": [],
  "script_handles": [],
  "view_script_handles": [],
  "editor_style_handles": [],
  "style_handles": ["wp-block-paragraph"],
  "view_style_handles": [],
  "variations": [],
  "block_hooks": {},
  "is_dynamic": false
}
```

### Context: edit
與 view 相同（此端點的 view 與 edit 回傳欄位幾乎一致）

### Context: embed
僅包含：`api_version`、`title`、`name`

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| 權限需求 | Feature 規格中所有已認證用戶皆可查詢 | WordPress 核心需要 `edit_posts` 能力，Subscriber 被拒絕。Contributor/Author/Editor/Administrator 均可存取 |
| 命名空間篩選 | Feature 描述依命名空間篩選 | WordPress 核心支援 `namespace` 查詢參數，也支援路徑 `/block-types/{namespace}` |
| 回傳欄位 | Feature 列出主要欄位 | 核心回傳更多欄位，包含 `allowed_blocks`、`selectors`、`block_hooks` 等 Feature 未列出的欄位 |
| 分頁 | Feature 未提及分頁 | 核心確實不分頁，一次回傳全部已註冊區塊類型 |
| 404 行為 | Feature 中未註冊區塊回傳 404 | 核心回傳 `rest_block_type_invalid` 錯誤碼，HTTP 404 |
