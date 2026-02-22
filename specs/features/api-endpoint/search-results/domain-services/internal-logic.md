> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 搜尋結果 (Search Results) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-search-controller.php`

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [搜尋 (LIST)](#21-搜尋-list)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

Search Results 為**公開端點**，不需認證即可搜尋已發布的公開內容。

| 操作 | Anonymous | Subscriber | Contributor | Author | Editor | Administrator |
|------|:---------:|:----------:|:-----------:|:------:|:------:|:-------------:|
| 搜尋公開內容 | OK | OK | OK | OK | OK | OK |

---

## 2. 各操作內部邏輯

### 2.1 搜尋 (LIST)

**端點**：`GET /wp/v2/search`

#### 權限檢查

- 無認證需求。任何人皆可搜尋。
- 僅回傳已發布（publish）的公開內容，不會暴露 draft、private、trash 等非公開狀態的內容。

#### 輸入驗證

| 參數 | 型別 | 規則 |
|------|------|------|
| search | string | **必填**。不得為空字串，否則回傳錯誤 |
| type | string | 選填。選擇搜尋處理器：`post`（預設）/ `term` / `post-format` |
| subtype | string / array | 選填。進一步篩選子類型：`any`（預設）或特定值（如 `post`、`page`、`category`、`post_tag`） |
| page | integer | 選填。頁碼（1-based），預設 1 |
| per_page | integer | 選填。每頁筆數，預設 10，最大 100。超過 100 回傳錯誤 |
| include | array[integer] | 選填。僅包含指定 ID |
| exclude | array[integer] | 選填。排除指定 ID |
| context | string | 選填。`view`（預設）/ `embed` |

#### 商業邏輯

1. 根據 `type` 參數選擇對應的搜尋處理器（Search Handler）：
   - **`post`（預設）**：搜尋文章與頁面。使用 `WP_REST_Post_Search_Handler`。
   - **`term`**：搜尋分類與標籤。使用 `WP_REST_Term_Search_Handler`。
   - **`post-format`**：搜尋文章格式。使用 `WP_REST_Post_Format_Search_Handler`。
2. `subtype` 進一步限定搜尋範圍：
   - `any`：搜尋所有子類型（例如 type=post 時，搜尋 post + page + 其他 public post types）。
   - 特定值：僅搜尋該子類型（如 `post` 僅搜尋文章，`page` 僅搜尋頁面）。
3. **僅搜尋已發布內容**：
   - Post handler：僅搜尋 `status=publish` 的 posts。
   - Term handler：僅搜尋公開的 taxonomy terms。
4. 分頁處理：
   - 透過 `per_page` 與 `page` 計算 offset。
   - 超出頁碼範圍時回傳空陣列（不回傳錯誤）。

#### 副作用

- 無。

---

## 3. 回應格式

### 各 Context 包含欄位

| 欄位 | view | embed | 說明 |
|------|:----:|:-----:|------|
| id | OK | OK | 結果項目的 ID |
| title | OK | OK | 結果項目的標題 |
| url | OK | OK | 結果項目的前台 URL |
| type | OK | -- | 搜尋類型（`post` / `term` / `post-format`） |
| subtype | OK | -- | 子類型（`post` / `page` / `category` / `post_tag` 等） |

### 回應 Headers

| Header | 說明 |
|--------|------|
| X-WP-Total | 符合條件的總筆數 |
| X-WP-TotalPages | 總頁數 |

---

## 4. 與 Feature 規格的差異

### Feature 未涵蓋的內部邏輯

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | 回應 HTTP Headers | `X-WP-Total` 與 `X-WP-TotalPages` headers | 已部分覆蓋（透過 total/total_pages 驗證值，但未驗證 HTTP headers） |
| G-02 | post-format 搜尋結果 | post-format 搜尋的具體回傳內容與結構 | 已觸及但未深度驗證 |
| G-03 | 自訂 post type 搜尋 | 支援搜尋自訂 post type（需 `show_in_rest=true`） | 未測試 |
| G-04 | 搜尋排序 | 預設依相關性排序，支援自訂排序 | 未測試排序行為 |
| G-05 | Link header | 回應中含 prev/next 分頁連結 | 未測試 |
| G-06 | 認證用戶搜尋 private 內容 | 認證用戶是否可搜尋到 private 狀態內容 | 未測試（規格僅確認 draft/private/trash 不出現在未認證搜尋中） |

### Feature 已涵蓋且與內部邏輯一致

- 公開端點，無需認證
- search 參數必填（空字串被拒絕）
- 預設搜尋 post 類型
- 支援 type 篩選（post/term/post-format）
- 支援 subtype 篩選（post/page/category/post_tag/any）
- 僅搜尋已發布內容（draft/private/trash 不出現）
- 分頁功能（per_page 最大 100、頁碼超出範圍回傳空陣列）
- include/exclude 篩選
- context 欄位控制（view/embed）
- 跨內容類型搜尋（subtype=any）
