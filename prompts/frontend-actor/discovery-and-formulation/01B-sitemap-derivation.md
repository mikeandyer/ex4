---
name: sitemap-derivation
description: Mechanically map completed feature files and ES Page Views to a frontend sitemap specification.
args:
  FEATURE_SPECS_DIR: ${SPECS_ROOT_DIR}/features
  SPECS_ROOT_DIR: specs-frontend
  BACKEND_SPECS_ROOT_DIR: specs
  API_SPECS_PATH: ${BACKEND_SPECS_ROOT_DIR}/api.yml
  ES_SPEC_PATH: ${SPECS_ROOT_DIR}/features/${DOMAIN}/es.md
  SITEMAP_SPECS_PATH: ${SPECS_ROOT_DIR}/sitemap.yml
input: ${ES_SPEC_PATH}, ${FEATURE_SPECS_DIR}/*.feature
output: ${SITEMAP_SPECS_PATH}
---

# Sitemap 推導

---

## 執行流程

1. **讀取 ES 的 Page Views** 和所有已完成的 Feature Files，提取路由資訊。
2. **套用映射規則**（見下方），一次性生成所有 route entries，產出完整的 `sitemap.yml` 草稿。
3. **將完整的 Sitemap 草稿呈現給用戶確認。** 不逐一確認每個 route，而是整體展示後由用戶指出需修改的部分。
4. 用戶可調整路徑、auth 設定、或 component 名稱。修正視為 Sub-question（不計入提問額度）。
5. 確認後輸出 `${SITEMAP_SPECS_PATH}`。

---

## 映射規則

### ES Page View → Route Entry

每個 ES Page View 對應一個 `sitemap.yml` route entry：

| ES Page View 欄位 | sitemap.yml 欄位 | 說明 |
|-------------------|-----------------|------|
| Route | `path` | URL 路徑（如 `/websites`, `/websites/:id`） |
| 名稱 | `name` | 頁面的中文名稱（用於 Gherkin 步驟中 `「...」頁面` 的對應） |
| — | `auth` | 從 Feature Background 推導（見下方） |
| API Calls | `api_calls` | 頁面載入或操作時呼叫的 API endpoints |
| Components | `components` | 頁面渲染的核心 UI 組件 |
| — | `features` | 與此頁面相關的 Feature File 檔名 |

### Auth 推導

從 Feature File 的 Background 推導認證需求：

- **`auth: required`**：Background 包含 `Given 用戶 "..." 已登入`
- **`auth: none`**：Background 不包含認證相關的 Given 語句
- **`auth: optional`**：頁面有登入/未登入兩種 Scenario（如首頁）

### 動態路徑參數

路徑中的 `:param` 需附帶 `params` 欄位說明來源：

```yaml
- path: /websites/:id
  params:
    - id: website_id    # 對應 api.yml 中的 path parameter
```

參數命名必須與 `${API_SPECS_PATH}` 中對應的 path parameter 一致（snake_case）。

### Features 推導

從 Feature Files 反向查找：若 Feature 的 Scenario 涉及此頁面（Given 中有 `用戶在「{name}」頁面` 或 When 中有 `用戶前往「{name}」頁面`），將其檔名列入 `features`。

### API Calls 交叉驗證

`api_calls` 中列出的每個 endpoint 必須存在於 `${API_SPECS_PATH}`。若發現 ES 中的 API Call 不存在於 `api.yml`，標記為 `(待後端新增)` 並通知用戶。

---

## 產出格式

```yaml
# Frontend Sitemap - Single Source of Truth for all pages
# 等同於後端的 api.yml，定義前端所有頁面的路由合約

pages:
  - path: /websites
    name: 網站列表
    auth: required
    api_calls:
      - GET /websites
    components:
      - WebsiteList
      - WebsiteCard
    features:
      - list-websites.feature

  - path: /websites/new
    name: 建立網站
    auth: required
    api_calls:
      - POST /websites
    components:
      - CreateWebsiteForm
    features:
      - create-website.feature

  - path: /websites/:id
    name: 網站詳情
    auth: required
    params:
      - id: website_id
    api_calls:
      - GET /websites/{website_id}
    components:
      - WebsiteDetail
      - DeploymentStatusBadge
    features:
      - website-detail.feature
```

---

## 核心約束

1. **Sitemap 中的每個 route 必須可追溯至 ES Page View 或 Feature File。不添加任何現有產出物中不存在的 route。**

2. **`name` 欄位是 Gherkin 步驟的橋樑。** Feature File 中的 `「網站列表」頁面` 必須與 sitemap.yml 中某個 entry 的 `name` 完全匹配。確保命名一致。

3. **`path` 使用 kebab-case，動態參數使用 `:param` 語法。**

   ```yaml
   # ✅ 正確
   - path: /websites/:id
   - path: /billing/checkout

   # ❌ 錯誤
   - path: /websites/{id}      # 不使用大括號
   - path: /billing_checkout   # 不使用 snake_case
   ```

4. **`api_calls` 使用與 `api.yml` 一致的格式：`METHOD /path`。**

   ```yaml
   # ✅ 正確：與 api.yml 對齊
   api_calls:
     - GET /websites
     - POST /websites

   # ❌ 錯誤：格式不一致
   api_calls:
     - getWebsites
     - /api/websites
   ```

5. **`components` 使用 PascalCase，對應 React 組件名稱。**

---

## 完成條件

當所有 route entries 皆經確認，輸出完整的 `${SITEMAP_SPECS_PATH}`。
