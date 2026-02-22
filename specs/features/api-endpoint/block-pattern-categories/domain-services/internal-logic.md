> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 區塊模式分類 (Block Pattern Categories) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-block-pattern-categories-controller.php`

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `edit_posts` | Contributor+ | 查詢區塊模式分類列表 |

> **關鍵**：此端點為唯讀。`permissions_check` 方法透過 `current_user_can('edit_posts')` 檢查權限。Subscriber 無此能力，被拒絕存取。

## 2. 各操作內部邏輯

### 2.1 ListBlockPatternCategories（列出所有區塊模式分類）

#### 權限檢查
- 呼叫 `current_user_can('edit_posts')`
- 未認證 → 401 `rest_cannot_view`
- Subscriber → 403 `rest_cannot_view`

#### 輸入驗證
- 無必填參數
- 不支援分頁、篩選或排序參數

#### 商業邏輯
1. 呼叫 `WP_Block_Pattern_Categories_Registry::get_instance()->get_all_registered()` 取得所有已註冊的區塊模式分類
2. 分類透過 `register_block_pattern_category()` 函式註冊
3. WordPress 核心預設註冊以下分類：
   - `banner`、`buttons`、`call-to-action`、`columns`、`contact`、`featured`
   - `footer`、`gallery`、`header`、`media`、`portfolio`、`posts`
   - `query`、`team`、`testimonials`、`text`、`about`、`services`
4. 佈景主題和外掛可透過 `register_block_pattern_category()` 新增自訂分類
5. 每個分類物件包含：
   - `name`：唯一識別名稱（如 `buttons`）
   - `label`：顯示標籤（如 `Buttons`）
   - `description`：描述文字（可選）

#### 副作用
- 無（唯讀操作，所有分類來自記憶體中的 registry）

## 3. 回應格式

```json
[
  {
    "name": "buttons",
    "label": "Buttons",
    "description": "A collection of button layouts."
  },
  {
    "name": "columns",
    "label": "Columns",
    "description": "Multi-column layouts."
  }
]
```

> 回應為陣列格式，不含分頁標頭。回傳順序依據註冊順序。

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| 分頁 | Feature 未提及分頁 | 核心確實不支援分頁，一次回傳全部 |
| description 欄位 | Feature 列出 description 欄位 | 核心的 `description` 為可選欄位，部分分類可能未提供描述 |
| 預設分類 | Feature 未列出預設分類 | 核心預設註冊約 18 個分類，佈景主題可新增或覆蓋 |
| 排序 | Feature 未提及排序 | 核心依據 `register_block_pattern_category()` 的呼叫順序回傳，無排序參數 |
