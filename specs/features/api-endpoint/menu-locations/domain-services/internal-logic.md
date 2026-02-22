> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 選單位置 (Menu Locations) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-menu-locations-controller.php`
>
> 此控制器為 **唯讀** 端點，提供佈景主題已註冊的選單位置資訊。

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [列表選單位置 (LIST)](#21-列表選單位置-list)
   - 2.2 [取得選單位置 (GET)](#22-取得選單位置-get)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

### 各角色 x 操作能力對照表

| 操作              | Subscriber | Contributor | Author | Editor | Admin |
|------------------|:----------:|:-----------:|:------:|:------:|:-----:|
| 列表選單位置       | --         | --          | --     | --     | OK    |
| 取得選單位置       | --         | --          | --     | --     | OK    |

### WordPress Capability 對照

| Capability             | 觸發時機                                     |
|------------------------|---------------------------------------------|
| `edit_theme_options`   | 所有操作皆需此能力（僅 Administrator 擁有）      |

---

## 2. 各操作內部邏輯

### 2.1 列表選單位置 (LIST)

**端點**：`GET /wp/v2/menu-locations`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 商業邏輯

1. 呼叫 `get_registered_nav_menus()` 取得佈景主題已註冊的所有選單位置。
2. 結合 `get_nav_menu_locations()` 取得各位置的選單指派狀態。
3. **無分頁**：一次回傳所有已註冊的位置。
4. 若佈景主題未註冊任何選單位置，回傳空陣列。

#### 副作用

- 無。

---

### 2.2 取得選單位置 (GET)

**端點**：`GET /wp/v2/menu-locations/{location}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. location 名稱不在已註冊的選單位置中回傳 404（`menu location not found`）。

#### 商業邏輯

- 以 location 名稱（slug）作為識別碼查詢。
- 若該位置尚未指派選單，`menu` 欄位回傳 0。

#### 副作用

- 無。

---

## 3. 回應格式

### 欄位總覽

| 欄位        | 型別    | 說明                                           |
|------------|--------|-----------------------------------------------|
| name       | string | 位置識別名稱（slug）                              |
| description| string | 位置的可讀描述（由佈景主題定義）                    |
| menu       | integer| 已指派的選單 ID；未指派時為 0                      |

### 特殊說明

- 此端點 **不支援分頁**（無 `X-WP-Total` / `X-WP-TotalPages` headers）。
- 此端點 **僅提供讀取**，無法透過 REST API 修改選單位置的指派（需透過 Nav Menus 的 locations 欄位間接管理）。

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案 **尚未覆蓋** 的項目：

| 編號 | 差異項目                        | WordPress Core 行為                                               | 目前規格狀態 |
|------|--------------------------------|------------------------------------------------------------------|------------|
| G-01 | Context 參數                    | 支援 `view` / `edit` / `embed` context                           | 未測試 context 參數對回應欄位的影響 |
| G-02 | 無分頁特性                       | 此端點不使用分頁機制，一次回傳所有結果                               | 已隱含覆蓋（查詢結果直接驗證數量） |
| G-03 | 位置與選單的動態關聯              | 位置的 `menu` 值取決於 `get_nav_menu_locations()` 的即時狀態         | 已測試已指派與未指派兩種情境 |
| G-04 | 佈景主題切換時的行為              | 切換佈景主題後已註冊的選單位置會改變                                  | 未測試 |
