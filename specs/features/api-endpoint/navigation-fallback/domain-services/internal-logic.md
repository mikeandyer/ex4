> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 備用導覽選單 (Navigation Fallback) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-navigation-fallback-controller.php`
>
> 此控制器提供單一 GET 端點，用於取得最適合的備用導覽選單。此端點的特殊之處在於 **GET 請求可能產生資料寫入的副作用**。

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [取得備用導覽選單 (GET FALLBACK)](#21-取得備用導覽選單-get-fallback)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

### 各角色 x 操作能力對照表

| 操作                  | Subscriber | Contributor | Author | Editor | Admin |
|----------------------|:----------:|:-----------:|:------:|:------:|:-----:|
| 取得備用導覽選單       | --         | --          | --     | --     | OK    |

### WordPress Capability 對照

此端點需要同時具備以下三項能力：

| Capability             | 觸發時機                                         |
|------------------------|------------------------------------------------|
| `create_posts`         | 對 `wp_navigation` post type 的建立權限            |
| `edit_theme_options`   | 編輯佈景主題選項的權限                               |
| `edit_posts`           | 對 `wp_navigation` post type 的編輯權限            |

> **重要**：由於需要同時具備 `create_posts`（wp_navigation）+ `edit_theme_options` + `edit_posts`，實際上僅 **Administrator** 角色滿足所有條件。Editor 雖然擁有 `edit_theme_options`，但在 WordPress 預設配置中對 `wp_navigation` 的 `create_posts` 權限映射可能不符合此端點的嚴格要求。

---

## 2. 各操作內部邏輯

### 2.1 取得備用導覽選單 (GET FALLBACK)

**端點**：`GET /wp/v2/navigation/fallback`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須同時擁有以下三項能力，否則回傳 403：
   - `create_posts`（wp_navigation post type）
   - `edit_theme_options`
   - `edit_posts`（wp_navigation post type）

#### 商業邏輯

此端點的核心邏輯是 **確保始終有一個可用的導覽選單**：

1. **查詢已發布的導航**：
   - 搜尋所有 `status=publish` 的 `wp_navigation` post。
   - 若找到一個或多個已發布的導航，回傳最適合的一個。
   - 選擇邏輯：通常回傳最近建立或修改的導航。

2. **自動建立行為**（關鍵特性）：
   - 若系統中 **沒有** 已發布的 `wp_navigation` post（僅有 draft 或完全沒有），則 **自動建立一個新的導航** 並回傳。
   - 這表示一個 GET 請求可能產生 **資料寫入的副作用**。
   - 自動建立的導航會設為 `publish` 狀態。

3. 回應中包含 `id` 欄位以及 HAL `_links` 指向完整導航資源的連結。

#### 副作用

| 情境                     | 副作用                                             |
|-------------------------|---------------------------------------------------|
| 已有 publish 導航        | 無副作用，僅回傳既有導航                              |
| 僅有 draft 或無導航       | **自動建立**一個新的 `wp_navigation` post（publish 狀態） |

#### Context 支援

- 支援 `view`、`edit`、`embed` context。
- 由於回應結構簡潔（僅含 `id`），context 的影響有限。

---

## 3. 回應格式

### 回應欄位

| 欄位  | 型別    | 說明                                    |
|------|--------|----------------------------------------|
| id   | integer| 備用導覽選單的 ID                         |

### HAL 連結

回應中包含 `_links` 物件，其中 `self` 連結指向完整的 navigation 資源：

```json
{
  "id": 123,
  "_links": {
    "self": [
      {
        "href": "/wp/v2/navigation/123"
      }
    ]
  }
}
```

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案 **尚未覆蓋** 的項目：

| 編號 | 差異項目                              | WordPress Core 行為                                                | 目前規格狀態 |
|------|---------------------------------------|-----------------------------------------------------------------|------------|
| G-01 | 自動建立的導航內容                      | 自動建立的導航可能包含預設的頁面連結（基於 Classic Menu 或 Pages 列表） | 未驗證自動建立的導航內容 |
| G-02 | 多個已發布導航時的選擇邏輯              | WordPress Core 有具體的排序邏輯決定「最適合」的導航                   | 未驗證選擇了哪一個（僅驗證 id 不為空） |
| G-03 | Classic Menu 遷移                      | 若系統有舊式 Classic Menu 但無 wp_navigation，可能遷移 Classic Menu  | 未測試 |
| G-04 | HAL _links                             | 回應含 `_links` 指向完整 navigation 資源                           | 未驗證 _links 結構 |
| G-05 | 自動建立導航的 status                   | 自動建立的導航應為 `publish` 狀態                                   | 未明確驗證自動建立的導航狀態 |
| G-06 | 冪等性                                 | 連續呼叫此端點應回傳同一個導航（第一次自動建立後，後續回傳既有的）      | 未測試 |
| G-07 | Editor 角色的精確權限                   | Feature 中 Editor 被拒絕，但 WP Core 的權限映射可能因配置而異        | 已測試 Editor 被拒絕 |
| G-08 | trash 狀態的導航處理                    | 系統僅有 trash 狀態的導航時是否視為「無導航」而自動建立                | 未測試 |
