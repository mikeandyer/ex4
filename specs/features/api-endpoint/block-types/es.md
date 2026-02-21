# 區塊類型管理 (Block Types) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/block-types/

## Actor（角色）

| 角色 | 說明 | 區塊類型相關能力 |
|------|------|-----------------|
| Administrator | 系統管理員 | 查看所有區塊類型，含 edit context |
| Editor | 編輯 | 查看所有區塊類型，含 edit context |
| Author | 作者 | 查看公開區塊類型 |
| Contributor | 投稿者 | 查看公開區塊類型 |
| Subscriber | 訂閱者 | 查看公開區塊類型 |

## Aggregate: BlockType（區塊類型聚合）

### 屬性

| 欄位 | 型別 | 說明 | Context |
|------|------|------|---------|
| api_version | integer | Block API 版本 | view, edit, embed |
| title | string | 區塊顯示名稱 | view, edit, embed |
| name | string | 區塊唯一名稱（namespace/name 格式） | view, edit, embed |
| description | string | 區塊描述 | view, edit |
| icon | string/null | 區塊圖示（Dashicon 或 SVG） | view, edit |
| attributes | object | 區塊屬性定義 | view, edit |
| provides_context | object | 提供給子區塊的 context | view, edit |
| uses_context | array(string) | 使用的父區塊 context | view, edit |
| supports | object | 區塊支援的功能（align, color, typography 等） | view, edit |
| category | string/null | 區塊分類（text, media, design, widgets, theme, embed） | view, edit |
| is_dynamic | boolean | 是否為動態渲染區塊 | view, edit |
| editor_script_handles | array(string) | 編輯器腳本 handles | view, edit |
| script_handles | array(string) | 前後端共用腳本 handles | view, edit |
| view_script_handles | array(string) | 前端腳本 handles | view, edit |
| editor_style_handles | array(string) | 編輯器樣式 handles | view, edit |
| style_handles | array(string) | 前後端共用樣式 handles | view, edit |
| styles | array(object) | 區塊樣式變體 | view, edit |
| variations | array(object) | 區塊變體 | view, edit |
| parent | array(string)/null | 父區塊限制 | view, edit |
| ancestor | array(string)/null | 祖先區塊限制 | view, edit |
| keywords | array(string) | 搜尋關鍵字 | view, edit |
| example | object/null | 預覽範例 | view, edit |
| textdomain | string/null | 國際化文字域 | view, edit |

### 常見內建區塊（範例）

| name | title | category | is_dynamic | 說明 |
|------|-------|----------|-----------|------|
| core/paragraph | Paragraph | text | false | 段落 |
| core/heading | Heading | text | false | 標題 |
| core/image | Image | media | false | 圖片 |
| core/list | List | text | false | 列表 |
| core/button | Button | design | false | 按鈕 |
| core/columns | Columns | design | false | 多欄 |
| core/group | Group | design | false | 群組 |
| core/embed | Embed | embed | false | 嵌入 |
| core/latest-posts | Latest Posts | widgets | true | 最新文章（動態） |
| core/archives | Archives | widgets | true | 彙整（動態） |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | 所有基本欄位 |
| edit | 編輯模式（需認證） | 所有欄位 |
| embed | 嵌入模式（精簡） | api_version, title, name |

## Queries（查詢）

### ListBlockTypes 區塊類型列表

- **端點**: `GET /wp/v2/block-types`
- **認證**: 必須
- **參數**:
  - context (view/edit/embed)
  - namespace (依命名空間篩選)
- **前置條件**:
  - 用戶已認證
- **後置條件**:
  - 回傳區塊類型物件陣列

### GetBlockTypeByNamespace 依命名空間取得區塊類型

- **端點**: `GET /wp/v2/block-types/<namespace>`
- **認證**: 必須
- **參數**: context (view/edit/embed)
- **前置條件**:
  - 用戶已認證
  - 命名空間存在
- **後置條件**:
  - 回傳該命名空間下所有區塊類型

### GetBlockType 取得單一區塊類型

- **端點**: `GET /wp/v2/block-types/<namespace>/<name>`
- **認證**: 必須
- **參數**: context (view/edit/embed)
- **前置條件**:
  - 用戶已認證
  - 區塊類型存在
- **後置條件**:
  - 回傳單一區塊類型物件

## 業務規則

### R1: 認證需求
- 所有區塊類型查詢操作均需認證
- 未認證用戶無法存取區塊類型資訊

### R2: 命名空間 (Namespace)
- 區塊名稱格式為 namespace/name（如 core/paragraph）
- 可依命名空間篩選，如 namespace=core 返回所有核心區塊
- WordPress 核心區塊使用 "core" 命名空間

### R3: 動態區塊
- is_dynamic=true 的區塊在伺服器端動態渲染
- is_dynamic=false 的區塊在用戶端靜態渲染
- 動態區塊通常為 widgets 類別的區塊

### R4: 區塊支援 (supports)
- supports 物件描述區塊支援的功能
- 常見支援：align（對齊）, color（顏色）, typography（排版）, spacing（間距）
- 支援設定影響編輯器 UI 中可用的控制項

### R5: 區塊分類
- text: 文字類（段落、標題、列表等）
- media: 媒體類（圖片、影片、音訊等）
- design: 設計類（按鈕、欄、群組等）
- widgets: 小工具類（最新文章、分類、彙整等）
- theme: 佈景主題類（導覽、站台標誌等）
- embed: 嵌入類（YouTube、Twitter 等）

### R6: 區塊變體 (variations)
- 區塊變體允許同一區塊有不同的預設設定
- 例如 core/embed 有 YouTube、Twitter 等變體
- 每個變體可有不同的 title、icon、attributes 預設值
