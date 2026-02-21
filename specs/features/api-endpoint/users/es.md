# 用戶管理 (Users) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/users/

## Actor（角色）

| 角色 | 說明 | 用戶相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 所有用戶操作（list_users, create_users, edit_users, delete_users） |
| Editor | 編輯 | 列出用戶（list_users）、查看用戶資料 |
| Author | 作者 | 查看已發布作者的公開資料、編輯自己的個人檔案 |
| Contributor | 投稿者 | 查看已發布作者的公開資料、編輯自己的個人檔案 |
| Subscriber | 訂閱者 | 查看已發布作者的公開資料、編輯自己的個人檔案 |

## Aggregate: User（用戶聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| id | integer | Y | 主鍵（唯讀） | view, edit, embed |
| username | string | Y | 登入帳號（建立時必填，建立後不可變更） | edit |
| name | string | N | 顯示名稱 | view, edit, embed |
| first_name | string | N | 名字 | edit |
| last_name | string | N | 姓氏 | edit |
| email | string | Y | 電子信箱（建立時必填，唯一） | edit |
| url | string | N | 個人網站 URL | view, edit, embed |
| description | string | N | 個人簡介 | view, edit |
| link | URI | Y | 個人檔案前台 URL（唯讀） | view, edit, embed |
| locale | string | N | 語系設定 | edit |
| nickname | string | N | 暱稱 | edit |
| slug | string | Y | 網址代稱，自動生成 | view, edit, embed |
| registered_date | datetime | Y | 註冊日期（唯讀） | edit |
| roles | array | N | 角色陣列，如 ["administrator"] | edit |
| password | string | Y | 密碼（僅寫入，建立時必填） | — |
| capabilities | object | Y | 能力對象（唯讀） | edit |
| extra_capabilities | object | Y | 額外能力對象（唯讀） | edit |
| avatar_urls | object | Y | 頭像 URL 對象（唯讀） | view, edit, embed |
| meta | object | N | 自訂中繼資料 | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | id, name, url, description, link, slug, avatar_urls, meta |
| edit | 編輯模式（需認證） | 所有欄位，含 username, email, first_name, last_name, locale, nickname, registered_date, roles, capabilities, extra_capabilities |
| embed | 嵌入模式（精簡） | id, name, url, link, slug, avatar_urls |

## Commands（命令）

### CreateUser 建立用戶

- **端點**: `POST /wp/v2/users`
- **認證**: 必須
- **參數**:
  - username (必填，唯一，建立後不可變更)
  - email (必填，唯一)
  - password (必填)
  - name, first_name, last_name, nickname
  - url, description, locale
  - roles (角色陣列，預設 ["subscriber"])
  - slug, meta
- **前置條件**:
  - 用戶已認證
  - 角色為 Administrator（具備 create_users 能力）
  - username 不得為空
  - email 不得為空且格式正確
  - password 不得為空
  - username 不可重複
  - email 不可重複
- **後置條件**:
  - 用戶已建立
  - slug 自動生成（從 username）
  - 預設角色為 subscriber（若未指定）
  - registered_date 自動設定為當前時間

### UpdateUser 更新用戶

- **端點**: `POST /wp/v2/users/{id}` 或 `PUT /wp/v2/users/{id}`
- **認證**: 必須
- **參數**:
  - name, first_name, last_name, nickname
  - email (唯一), url, description, locale
  - roles (僅 Administrator 可變更)
  - password, slug, meta
- **前置條件**:
  - 用戶已認證
  - 編輯自己：任何已認證用戶
  - 編輯他人：需 edit_users 能力（Administrator）
  - 用戶存在
  - username 不可變更
  - email 不可與其他用戶重複
- **後置條件**:
  - 用戶資料已更新
  - 若變更 email，新 email 唯一

### DeleteUser 刪除用戶

- **端點**: `DELETE /wp/v2/users/{id}?force=true&reassign={id}`
- **認證**: 必須
- **參數**:
  - force (必填，必須為 true)
  - reassign (必填，要將內容轉移至的用戶 ID)
- **前置條件**:
  - 用戶已認證
  - 角色為 Administrator（具備 delete_users 能力）
  - 目標用戶存在
  - force=true（用戶不支援移至回收桶）
  - reassign 為必填且目標用戶存在
  - 不可刪除自己
- **後置條件**:
  - 用戶從系統中永久移除
  - 用戶的所有內容（文章等）轉移至 reassign 指定的用戶

## Queries（查詢）

### GetUser 取得單一用戶

- **端點**: `GET /wp/v2/users/{id}`
- **特殊端點**: `GET /wp/v2/users/me`（取得當前登入用戶）
- **認證**: 視情況而定
- **參數**: context (view/edit/embed)
- **前置條件**:
  - 已發布作者（has_published_posts）: 任何人可查看 view context
  - 未發布作者: 需認證且具備 list_users 能力
  - context=edit: 需認證且具備 edit_users 能力（或查看自己）
  - /me 端點: 必須認證

### ListUsers 用戶列表

- **端點**: `GET /wp/v2/users`
- **認證**: 可選
- **參數**:
  - 分頁: page, per_page, offset
  - Context: context (view/edit/embed)
  - 篩選: search, exclude, include, slug, roles, capabilities, who, has_published_posts
  - 排序: orderby (id/include/name/registered_date/slug/url), order (asc/desc)
- **前置條件**:
  - 未認證: 僅返回有已發布文章的作者（公開資料）
  - 已認證但無 list_users: 僅返回有已發布文章的作者
  - 已認證且具備 list_users（Administrator）: 可查看所有用戶
  - context=edit 需認證且具備 list_users
  - roles 篩選需認證且具備 list_users

## 業務規則

### R1: Slug 自動生成
- 從 username 自動產生 slug
- slug 重複時自動加數字後綴（john → john-2）
- 可透過 slug 欄位自訂覆蓋

### R2: 角色權限矩陣

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 列出用戶（公開） | ✓ (僅已發布作者) | ✓ (僅已發布作者) | ✓ (僅已發布作者) | ✓ (僅已發布作者) | ✓ (所有用戶) |
| 建立用戶 | ✗ | ✗ | ✗ | ✗ | ✓ |
| 查看用戶（公開） | ✓ (僅已發布作者) | ✓ (僅已發布作者) | ✓ (僅已發布作者) | ✓ (僅已發布作者) | ✓ |
| 編輯自己 | ✓ | ✓ | ✓ | ✓ | ✓ |
| 編輯他人 | ✗ | ✗ | ✗ | ✗ | ✓ |
| 刪除用戶 | ✗ | ✗ | ✗ | ✗ | ✓ |
| 變更角色 | ✗ | ✗ | ✗ | ✗ | ✓ |

### R3: Username 不可變更
- username 在建立後即為不可變更（immutable）
- 更新用戶時傳入 username 欄位應被忽略或報錯

### R4: Email 唯一性
- 每個用戶的 email 必須唯一
- 建立或更新時若 email 已被其他用戶使用，操作應失敗

### R5: 密碼為僅寫入欄位
- password 欄位僅在建立或更新時可寫入
- 任何查詢回應中不會包含 password 欄位

### R6: 刪除用戶需內容轉移
- 刪除用戶時必須提供 reassign 參數
- reassign 指定的用戶必須存在
- 被刪除用戶的所有文章等內容將轉移至 reassign 用戶
- 不可刪除自己

### R7: /me 端點
- `GET /wp/v2/users/me` 等同於 `GET /wp/v2/users/{current_user_id}`
- 必須已認證
- 回傳當前登入用戶的完整資料

### R8: Context 回應控制
- view（預設）: 回傳公開欄位（id, name, url, description, link, slug, avatar_urls, meta）
- edit: 回傳所有欄位含敏感資訊（email, roles, capabilities），需認證且有權限
- embed: 精簡回應，僅含必要欄位（id, name, url, link, slug, avatar_urls）
