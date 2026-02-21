# 文章類型管理 (Post Types) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/post-types/

## Actor（角色）

| 角色 | 說明 | 文章類型相關能力 |
|------|------|-----------------|
| Administrator | 系統管理員 | 查看所有文章類型，含 edit context |
| Editor | 編輯 | 查看所有文章類型，含 edit context |
| Author | 作者 | 查看公開文章類型 |
| Contributor | 投稿者 | 查看公開文章類型 |
| Subscriber | 訂閱者 | 查看公開文章類型 |

## Aggregate: PostType（文章類型聚合）

### 屬性

| 欄位 | 型別 | 說明 | Context |
|------|------|------|---------|
| name | string | 文章類型顯示名稱 | view, edit, embed |
| slug | string | 文章類型代稱（唯一識別） | view, edit, embed |
| description | string | 文章類型描述 | view, edit |
| hierarchical | boolean | 是否為階層式（如頁面） | view, edit |
| has_archive | boolean/string | 是否有彙整頁面 | view, edit |
| taxonomies | array(string) | 關聯的分類法 slug 陣列 | view, edit |
| rest_base | string | REST API 基礎路由 | view, edit |
| rest_namespace | string | REST API 命名空間 | view, edit |
| icon | string/null | 圖示名稱 | view, edit |
| viewable | boolean | 是否可在前台檢視 | edit |
| capabilities | object | 權限設定 | edit |
| supports | object | 支援的功能（title, editor, thumbnail 等） | edit |
| labels | object | UI 標籤集合 | edit |
| visibility | object | 可見性設定 | edit |

### 內建文章類型

| slug | name | hierarchical | has_archive | taxonomies | 說明 |
|------|------|-------------|-------------|------------|------|
| post | Posts | false | false | ["category", "post_tag"] | 文章 |
| page | Pages | true | false | [] | 頁面（階層式） |
| attachment | Media | false | false | [] | 附件媒體 |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | name, slug, description, hierarchical, has_archive, taxonomies, rest_base, rest_namespace, icon |
| edit | 編輯模式（需認證） | 所有欄位，含 viewable, capabilities, supports, labels, visibility |
| embed | 嵌入模式（精簡） | name, slug, icon |

## Queries（查詢）

### ListPostTypes 文章類型列表

- **端點**: `GET /wp/v2/types`
- **認證**: 可選（公開文章類型無需認證，edit context 需認證）
- **參數**:
  - context (view/edit/embed)
- **前置條件**:
  - context=edit 需認證且有相應權限
- **後置條件**:
  - 回傳文章類型物件集合（以 slug 為 key 的 object）

### GetPostType 取得單一文章類型

- **端點**: `GET /wp/v2/types/<type>`
- **認證**: 可選
- **參數**: context (view/edit/embed)
- **前置條件**:
  - 文章類型 slug 存在
  - context=edit 需認證且有相應權限
- **後置條件**:
  - 回傳單一文章類型物件

## 業務規則

### R1: 公開讀取
- 公開文章類型的 view/embed context 無需認證
- edit context 需認證且具備 edit_posts 等能力

### R2: 階層式與非階層式
- page 為階層式文章類型（hierarchical=true），支援父子結構
- post 為非階層式文章類型（hierarchical=false）
- attachment 為非階層式

### R3: 分類法關聯
- 每種文章類型可關聯不同的分類法
- post 預設關聯 category 和 post_tag
- page 和 attachment 預設不關聯分類法

### R4: 支援功能
- supports 物件描述文章類型支援的功能，如 title, editor, thumbnail, excerpt 等
- 僅在 edit context 回傳
