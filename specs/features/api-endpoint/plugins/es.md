# 外掛管理 (Plugins) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/plugins/

## Actor（角色）

| 角色 | 說明 | 外掛相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 所有外掛操作（安裝、啟用、停用、刪除） |
| Editor | 編輯 | 無外掛管理權限 |
| Author | 作者 | 無外掛管理權限 |
| Contributor | 投稿者 | 無外掛管理權限 |
| Subscriber | 訂閱者 | 無外掛管理權限 |

## Aggregate: Plugin（外掛聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| plugin | string | Y | 外掛識別碼，如 "akismet/akismet"（唯讀） | view, edit, embed |
| status | PluginStatus | Y | 狀態（active / inactive） | view, edit |
| name | string | Y | 外掛名稱（唯讀） | view, edit, embed |
| plugin_uri | URI | N | 外掛官網 URL（唯讀） | view, edit |
| author | string | N | 外掛作者（唯讀） | view, edit |
| author_uri | URI | N | 作者網站 URL（唯讀） | view, edit |
| description | object (raw/rendered) | N | 外掛描述（唯讀） | view, edit |
| version | string | Y | 外掛版本號（唯讀） | view, edit |
| network_only | boolean | N | 是否僅限多站網路（唯讀） | view, edit |
| requires_wp | string | N | 最低 WordPress 版本需求（唯讀） | view, edit |
| requires_php | string | N | 最低 PHP 版本需求（唯讀） | view, edit |
| textdomain | string | N | 外掛的文字域（唯讀） | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | 基本欄位 |
| edit | 編輯模式（需認證） | 所有欄位，含 description.raw |
| embed | 嵌入模式（精簡） | plugin, status, name |

### 狀態生命週期

```
  ┌──────────┐    啟用     ┌──────────┐
  │ INACTIVE │ ──────────► │  ACTIVE  │
  │ (未啟用) │ ◄────────── │ (已啟用) │
  └────┬─────┘    停用     └──────────┘
       │
       ▼
  ┌──────────┐
  │  DELETE   │ ← 僅 inactive 狀態可刪除
  │ (已刪除) │
  └──────────┘
```

## Commands（命令）

### InstallPlugin 安裝外掛

- **端點**: `POST /wp/v2/plugins`
- **認證**: 必須
- **參數**:
  - slug (必填): WordPress.org 外掛目錄的 slug
  - status (選填): 安裝後的狀態（預設 inactive）
- **前置條件**:
  - 用戶已認證
  - 角色為 Administrator
  - slug 對應有效的 WordPress.org 外掛
  - 外掛尚未安裝
- **後置條件**:
  - 外掛已安裝到系統中
  - 狀態為指定值（預設 inactive）

### ActivatePlugin 啟用外掛

- **端點**: `POST /wp/v2/plugins/{plugin}` 或 `PUT /wp/v2/plugins/{plugin}`
- **認證**: 必須
- **參數**:
  - status: "active"
- **前置條件**:
  - 用戶已認證
  - 角色為 Administrator
  - 外掛已安裝
- **後置條件**:
  - 外掛狀態變為 active

### DeactivatePlugin 停用外掛

- **端點**: `POST /wp/v2/plugins/{plugin}` 或 `PUT /wp/v2/plugins/{plugin}`
- **認證**: 必須
- **參數**:
  - status: "inactive"
- **前置條件**:
  - 用戶已認證
  - 角色為 Administrator
  - 外掛已安裝且為 active
- **後置條件**:
  - 外掛狀態變為 inactive

### DeletePlugin 刪除外掛

- **端點**: `DELETE /wp/v2/plugins/{plugin}`
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 角色為 Administrator
  - 外掛已安裝
  - 外掛狀態為 inactive（必須先停用）
- **後置條件**:
  - 外掛從系統中移除
  - 外掛檔案從伺服器刪除

## Queries（查詢）

### GetPlugin 取得單一外掛

- **端點**: `GET /wp/v2/plugins/{plugin}`
- **認證**: 必須
- **參數**: context (view/edit/embed)
- **前置條件**:
  - 用戶已認證
  - 角色為 Administrator
  - 外掛存在

### ListPlugins 外掛列表

- **端點**: `GET /wp/v2/plugins`
- **認證**: 必須
- **參數**:
  - Context: context (view/edit/embed)
  - 篩選: status (active/inactive), search
- **前置條件**:
  - 用戶已認證
  - 角色為 Administrator

## 業務規則

### R1: 權限要求
- 所有外掛操作均需要 `activate_plugins` 和 `manage_network_plugins` 能力
- 實務上僅 Administrator 角色具備此能力
- 非 Administrator 的任何操作均回傳 403

### R2: 外掛識別碼格式
- 格式為 `{directory}/{file}` 或 `{file}`
- 例如：`akismet/akismet`、`hello-dolly/hello`
- 識別碼在 API 路由中使用時需進行 URL 編碼

### R3: 安裝來源
- 僅支援從 WordPress.org 外掛目錄安裝
- 透過 slug 識別外掛（例如 `akismet`）
- 不支援上傳 zip 檔或從外部 URL 安裝

### R4: 刪除前置條件
- 外掛必須處於 inactive 狀態才能刪除
- 嘗試刪除 active 的外掛會回傳錯誤
- 這是為了避免在運行中移除外掛造成系統不穩定

### R5: 角色權限矩陣

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 列表外掛 | ✗ | ✗ | ✗ | ✗ | ✓ |
| 安裝外掛 | ✗ | ✗ | ✗ | ✗ | ✓ |
| 啟用/停用外掛 | ✗ | ✗ | ✗ | ✗ | ✓ |
| 刪除外掛 | ✗ | ✗ | ✗ | ✗ | ✓ |
| 查看外掛 | ✗ | ✗ | ✗ | ✗ | ✓ |

### R6: Context 回應控制
- view（預設）: 回傳基本欄位
- edit: 回傳所有欄位，含 description.raw
- embed: 精簡回應，僅含 plugin, status, name
