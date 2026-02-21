# 區塊目錄項目 (Block Directory Items) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/block-directory-items/

## Actor（角色）

| 角色 | 說明 | 區塊目錄搜尋能力 |
|------|------|-----------------|
| Administrator | 系統管理員 | install_plugins — 可搜尋區塊目錄 |
| Editor | 編輯 | 無 install_plugins，無法搜尋區塊目錄 |
| Author | 作者 | 無 install_plugins，無法搜尋區塊目錄 |
| Contributor | 投稿者 | 無 install_plugins，無法搜尋區塊目錄 |
| Subscriber | 訂閱者 | 無 install_plugins，無法搜尋區塊目錄 |

## Aggregate: BlockDirectoryItem（區塊目錄項目聚合）

### 屬性

| 欄位 | 型別 | 說明 | Context |
|------|------|------|---------|
| name | string | 區塊命名空間/名稱（如 developer/block-name） | view |
| title | string | 區塊顯示標題 | view |
| description | string | 區塊說明 | view |
| id | string | 區塊 slug（WordPress.org 外掛 slug） | view |
| rating | number | 評分（0~100） | view |
| rating_count | integer | 評分次數 | view |
| active_installs | integer | 活躍安裝數 | view |
| author_block_rating | number | 作者的區塊平均評分 | view |
| author_block_count | integer | 作者的區塊總數 | view |
| author | string | 作者名稱 | view |
| icon | URI | 區塊圖示 URL | view |
| last_updated | datetime | 最後更新日期 | view |
| humanized_updated | string | 人類可讀的更新時間（如 "2 months ago"） | view |

### 查詢參數

| 參數 | 型別 | 必填 | 預設值 | 說明 |
|------|------|------|--------|------|
| term | string | Y | — | 搜尋關鍵字（必填） |
| page | integer | N | 1 | 分頁頁碼 |
| per_page | integer | N | 10 | 每頁筆數 |
| context | string | N | view | 回應上下文 |

## Queries（查詢）

### SearchBlockDirectoryItems 搜尋區塊目錄

- **端點**: `GET /wp/v2/block-directory/search`
- **認證**: 必須（僅 Administrator）
- **能力**: install_plugins
- **參數**: term (必填), page, per_page, context
- **前置條件**:
  - 用戶已認證
  - 用戶具備 install_plugins 能力（僅 Administrator）
  - term 參數為必填（不可為空）
- **後置條件**:
  - 回傳 WordPress.org 區塊目錄的搜尋結果
  - 每筆結果包含完整的區塊資訊（name, title, description, rating 等）
  - 支援分頁

## 業務規則

### R1: 僅 Administrator 可搜尋
- 搜尋區塊目錄需要 install_plugins 能力
- 在預設 WordPress 角色中，僅 Administrator 擁有此能力
- 此限制是因為搜尋結果通常用於安裝外掛

### R2: 搜尋 WordPress.org 目錄
- 此端點代理搜尋 WordPress.org 的外掛目錄
- 僅回傳包含區塊的外掛
- 搜尋結果來自外部服務，可能受網路延遲影響

### R3: term 參數必填
- 必須提供 term 搜尋關鍵字
- 此端點不支援瀏覽全部區塊，僅支援搜尋

### R4: 分頁
- 預設每頁 10 筆結果
- 支援 page 與 per_page 參數進行分頁

### R5: 回應欄位
- 包含區塊的完整資訊：名稱、標題、說明、評分、安裝數等
- humanized_updated 提供人類可讀的更新時間
- icon 為區塊圖示的 URL
