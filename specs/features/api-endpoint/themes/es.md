# 佈景主題管理 (Themes) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/themes/

## Actor（角色）

| 角色 | 說明 | 佈景主題相關能力 |
|------|------|-----------------|
| Administrator | 系統管理員 | 查看所有佈景主題（含 active/inactive），具備 switch_themes 能力 |
| Editor | 編輯 | 查看啟用中的佈景主題 |
| Author | 作者 | 查看啟用中的佈景主題 |
| Contributor | 投稿者 | 查看啟用中的佈景主題 |
| Subscriber | 訂閱者 | 查看啟用中的佈景主題 |

## Aggregate: Theme（佈景主題聚合）

### 屬性

| 欄位 | 型別 | 說明 | Context |
|------|------|------|---------|
| stylesheet | string | 佈景主題 stylesheet 識別碼（唯一） | view, edit, embed |
| template | string | 父佈景主題 stylesheet（子佈景主題適用） | view, edit, embed |
| name | object (raw/rendered) | 佈景主題名稱 | view, edit, embed |
| description | object (raw/rendered) | 佈景主題描述 | view, edit |
| author | object (raw/rendered) | 佈景主題作者 | view, edit |
| version | string | 版本號 | view, edit |
| requires_wp | string | 最低 WordPress 版本需求 | view, edit |
| requires_php | string | 最低 PHP 版本需求 | view, edit |
| is_block_theme | boolean | 是否為區塊佈景主題 | view, edit |
| screenshot | URI | 佈景主題截圖 URL | view, edit |
| status | string | 狀態（active/inactive） | view, edit |
| theme_supports | object | 佈景主題支援的功能 | view, edit |
| tags | object (raw/rendered) | 佈景主題標籤 | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | 所有基本欄位 |
| edit | 編輯模式（需認證） | 所有欄位 |
| embed | 嵌入模式（精簡） | stylesheet, template, name |

## Queries（查詢）

### ListThemes 佈景主題列表

- **端點**: `GET /wp/v2/themes`
- **認證**: 必須（列表操作需認證）
- **參數**:
  - status (active/inactive)
- **前置條件**:
  - 用戶已認證
  - 查看 inactive 佈景主題需要 switch_themes 能力（通常為 Administrator）
  - 查看 active 佈景主題需要 edit_posts 等基本能力
- **後置條件**:
  - 回傳佈景主題物件陣列

### GetTheme 取得單一佈景主題

- **端點**: `GET /wp/v2/themes/<stylesheet>`
- **認證**: 必須
- **參數**: context (view/edit/embed)
- **前置條件**:
  - 用戶已認證
  - 佈景主題 stylesheet 存在
  - 查看 inactive 佈景主題需要 switch_themes 能力
- **後置條件**:
  - 回傳單一佈景主題物件

## 業務規則

### R1: 認證需求
- 佈景主題列表和取得操作均需認證
- 未認證用戶無法存取任何佈景主題資訊

### R2: active vs inactive 權限
- 任何已認證用戶均可查看 active（啟用中）佈景主題
- 查看 inactive（未啟用）佈景主題需要 switch_themes 能力（通常僅 Administrator）

### R3: 區塊佈景主題
- is_block_theme 標示該佈景主題是否為全站編輯的區塊佈景主題
- 區塊佈景主題使用模板和區塊進行頁面佈局

### R4: 子佈景主題
- 子佈景主題的 template 欄位指向父佈景主題的 stylesheet
- 非子佈景主題的 template 等於自身的 stylesheet

### R5: 佈景主題支援
- theme_supports 描述佈景主題支援的 WordPress 功能
- 包含如 align-wide, custom-header, custom-logo, editor-color-palette 等
