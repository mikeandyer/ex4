# 分類法管理 (Taxonomies) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/taxonomies/

## Actor（角色）

| 角色 | 說明 | 分類法相關能力 |
|------|------|---------------|
| Administrator | 系統管理員 | 查看所有分類法，含 edit context |
| Editor | 編輯 | 查看所有分類法，含 edit context |
| Author | 作者 | 查看公開分類法 |
| Contributor | 投稿者 | 查看公開分類法 |
| Subscriber | 訂閱者 | 查看公開分類法 |

## Aggregate: Taxonomy（分類法聚合）

### 屬性

| 欄位 | 型別 | 說明 | Context |
|------|------|------|---------|
| name | string | 分類法顯示名稱 | view, edit, embed |
| slug | string | 分類法代稱（唯一識別） | view, edit, embed |
| description | string | 分類法描述 | view, edit |
| hierarchical | boolean | 是否為階層式（如分類） | view, edit |
| types | array(string) | 關聯的文章類型 slug 陣列 | view, edit |
| rest_base | string | REST API 基礎路由 | view, edit |
| rest_namespace | string | REST API 命名空間 | view, edit |
| capabilities | object | 權限設定 | edit |
| labels | object | UI 標籤集合 | edit |
| show_cloud | boolean | 是否顯示標籤雲 | edit |
| visibility | object | 可見性設定 | edit |

### 內建分類法

| slug | name | hierarchical | types | 說明 |
|------|------|-------------|-------|------|
| category | Categories | true | ["post"] | 分類（階層式） |
| post_tag | Tags | false | ["post"] | 標籤（非階層式） |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | name, slug, description, hierarchical, types, rest_base, rest_namespace |
| edit | 編輯模式（需認證） | 所有欄位，含 capabilities, labels, show_cloud, visibility |
| embed | 嵌入模式（精簡） | name, slug |

## Queries（查詢）

### ListTaxonomies 分類法列表

- **端點**: `GET /wp/v2/taxonomies`
- **認證**: 可選（公開分類法無需認證，edit context 需認證）
- **參數**:
  - context (view/edit/embed)
  - type (依文章類型 slug 篩選)
- **前置條件**:
  - context=edit 需認證且有相應權限
- **後置條件**:
  - 回傳分類法物件集合（以 slug 為 key 的 object）

### GetTaxonomy 取得單一分類法

- **端點**: `GET /wp/v2/taxonomies/<taxonomy>`
- **認證**: 可選
- **參數**: context (view/edit/embed)
- **前置條件**:
  - 分類法 slug 存在
  - context=edit 需認證且有相應權限
- **後置條件**:
  - 回傳單一分類法物件

## 業務規則

### R1: 公開讀取
- 公開分類法的 view/embed context 無需認證
- edit context 需認證且具備 manage_terms 等能力

### R2: 依文章類型篩選
- 可透過 type 參數篩選僅回傳與指定文章類型關聯的分類法
- 例：type=post 回傳 category 和 post_tag

### R3: 階層式與非階層式
- category 為階層式分類法（hierarchical=true），支援父子結構
- post_tag 為非階層式分類法（hierarchical=false），為扁平結構
