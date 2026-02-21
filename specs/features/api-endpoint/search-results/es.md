# 搜尋結果 (Search Results) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/search-results/

## Actor（角色）

| 角色 | 說明 | 搜尋相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 可搜尋所有公開內容 |
| Editor | 編輯 | 可搜尋所有公開內容 |
| Author | 作者 | 可搜尋所有公開內容 |
| Contributor | 投稿者 | 可搜尋所有公開內容 |
| Subscriber | 訂閱者 | 可搜尋所有公開內容 |
| 未認證用戶 | 訪客 | 可搜尋所有公開內容 |

## Aggregate: SearchResult（搜尋結果聚合）

### 屬性

| 欄位 | 型別 | 說明 | Context |
|------|------|------|---------|
| id | integer | 物件 ID | view, embed |
| title | string | 物件標題（已渲染） | view, embed |
| url | URI | 物件的前台 URL | view, embed |
| type | string | 物件類型（post/term/post-format） | view, embed |
| subtype | string | 物件子類型（post/page/category/post_tag） | view, embed |

### 查詢參數

| 參數 | 型別 | 預設值 | 說明 |
|------|------|--------|------|
| search | string | — | 搜尋關鍵字（必要條件） |
| type | string | post | 搜尋類型：post, term, post-format |
| subtype | string | any | 子類型篩選：post, page, category, post_tag 等 |
| page | integer | 1 | 分頁頁碼 |
| per_page | integer | 10 | 每頁筆數（1~100） |
| context | string | view | 回應上下文：view, embed |
| exclude | array | — | 排除的物件 ID |
| include | array | — | 限定的物件 ID |

## Queries（查詢）

### ListSearchResults 搜尋結果列表

- **端點**: `GET /wp/v2/search`
- **認證**: 不需要（搜尋公開內容）
- **參數**: search, type, subtype, page, per_page, context, exclude, include
- **前置條件**:
  - search 參數為必填（不可為空）
  - per_page 不可超過 100
  - type 必須為有效值（post/term/post-format）
- **後置條件**:
  - 回傳符合條件的搜尋結果陣列
  - 每筆結果包含 id, title, url, type, subtype
  - 支援跨內容類型搜尋（文章、頁面、分類、標籤）
  - 結果依相關性排序

## 業務規則

### R1: 僅搜尋公開內容
- 搜尋結果僅包含已發布（public）的內容
- 不包含 draft、private、trash 狀態的文章
- 不需要認證即可使用

### R2: 跨內容類型搜尋
- type=post: 搜尋文章與頁面（可透過 subtype 進一步篩選）
- type=term: 搜尋分類與標籤（可透過 subtype 進一步篩選）
- type=post-format: 搜尋文章格式

### R3: 預設行為
- 未指定 type 時預設搜尋 post 類型
- 未指定 subtype 時搜尋該 type 下的所有子類型
- 預設每頁 10 筆，依相關性排序

### R4: Context 回應範圍
- view（預設）: 回傳 id, title, url, type, subtype
- embed: 與 view 相同的精簡結構
