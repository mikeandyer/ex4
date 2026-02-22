> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 應用程式密碼 (Application Passwords) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-application-passwords-controller.php`

## 1. 權限模型

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 建立（為自己） | 允許 | 允許 | 允許 | 允許 | 允許 |
| 建立（為他人） | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 取得（自己的） | 允許 | 允許 | 允許 | 允許 | 允許 |
| 取得（他人的） | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 列出（自己的） | 允許 | 允許 | 允許 | 允許 | 允許 |
| 列出（他人的） | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 更新（自己的） | 允許 | 允許 | 允許 | 允許 | 允許 |
| 更新（他人的） | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 刪除（自己的） | 允許 | 允許 | 允許 | 允許 | 允許 |
| 刪除（他人的） | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| 刪除全部（自己的） | 允許 | 允許 | 允許 | 允許 | 允許 |
| 刪除全部（他人的） | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 |
| Introspect（自己正在使用的） | 允許 | 允許 | 允許 | 允許 | 允許 |

核心能力對應：

- **edit_user** — 決定是否可操作目標用戶的應用程式密碼。擁有者對自己的資源隱含此能力；Administrator 對所有用戶擁有此能力。
- 此 API **不依賴角色層級**（不像 Comments 需 Editor+），而是依據「擁有者或 Administrator」模型。
- 所有操作均需認證。匿名用戶完全無法存取。

## 2. 各操作內部邏輯

### 2.1 CreateApplicationPassword 建立應用程式密碼

#### 權限檢查

1. 必須已認證。
2. 擁有者可為自己建立（任何角色，包括 Subscriber）。
3. Administrator 可為任何用戶建立。
4. 非擁有者且非 Administrator → 拒絕（403）。
5. 目標用戶必須存在，否則回傳 404。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| name | 必填。至少 1 個字元，不得全為空白字元。 |
| app_id | 可選。UUID 格式。若未提供，由系統自動產生。 |

#### 商業邏輯

1. 密碼由伺服器端自動產生（`WP_Application_Passwords::create_new_application_password()`）。
2. 密碼以分段格式回傳（chunked format，如 `xxxx xxxx xxxx xxxx xxxx xxxx`），方便人類閱讀與輸入。
3. 密碼明文**僅在建立回應中返回一次**，之後永遠無法再取得。系統僅儲存雜湊值。
4. `uuid` 由系統自動產生，作為應用程式密碼的唯一識別碼。
5. `created` 自動設為當前時間。
6. `last_used` 及 `last_ip` 初始為 null。
7. 成功回傳 **201 Created**。

#### 副作用

- 觸發 `wp_create_application_password` action。
- 密碼經 `wp_hash_password()` 雜湊後儲存於 `usermeta`。

---

### 2.2 GetApplicationPassword 取得單一應用程式密碼

#### 權限檢查

1. 必須已認證。
2. 擁有者可取得自己的。
3. Administrator 可取得任何用戶的。
4. 非擁有者且非 Administrator → 拒絕（403）。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| user_id | 必填。用戶必須存在，否則回傳 404。 |
| uuid | 必填。應用程式密碼必須存在，否則回傳 404。 |

#### 商業邏輯

- 回傳欄位：`uuid`、`app_id`、`name`、`created`、`last_used`、`last_ip`。
- 密碼明文**永遠不會包含在回應中**。

#### 副作用

- 無。

---

### 2.3 ListApplicationPasswords 應用程式密碼列表

#### 權限檢查

1. 必須已認證。
2. 擁有者可列出自己的。
3. Administrator 可列出任何用戶的。
4. 非擁有者且非 Administrator → 拒絕（403）。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| user_id | 必填。用戶必須存在，否則回傳 404。 |
| context | 可選。`view`（預設）/ `edit` / `embed`。 |

#### 商業邏輯

- **無分頁機制**：回傳該用戶的所有應用程式密碼（不支援 `per_page`、`page` 參數）。
- 若用戶無應用程式密碼，回傳空陣列 `[]`。
- 密碼明文永遠不會包含在列表回應中。
- 回傳欄位依 `context` 而定（見第 3 節）。

#### 副作用

- 無。

---

### 2.4 UpdateApplicationPassword 更新應用程式密碼

#### 權限檢查

1. 必須已認證。
2. 擁有者可更新自己的。
3. Administrator 可更新任何用戶的。
4. 非擁有者且非 Administrator → 拒絕（403）。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| user_id | 必填。用戶必須存在，否則回傳 404。 |
| uuid | 必填。應用程式密碼必須存在，否則回傳 404。 |
| name | 可更新。新名稱至少 1 個字元。 |
| app_id | **不可變更**（immutable）。 |

#### 商業邏輯

- 僅 `name` 欄位可更新。
- `app_id` 在建立後即不可變更。
- 回應包含更新後的完整中繼資料，但**永遠不包含密碼明文**。

#### 副作用

- 觸發 `wp_update_application_password` action。

---

### 2.5 DeleteApplicationPassword 刪除單一應用程式密碼

#### 權限檢查

1. 必須已認證。
2. 擁有者可刪除自己的。
3. Administrator 可刪除任何用戶的。
4. 非擁有者且非 Administrator → 拒絕（403）。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| user_id | 必填。用戶必須存在，否則回傳 404。 |
| uuid | 必填。應用程式密碼必須存在，否則回傳 404。 |

#### 商業邏輯

- **永久刪除**，無回收桶機制。
- 從 `usermeta` 中移除對應的應用程式密碼記錄。

#### 副作用

- 觸發 `wp_delete_application_password` action。

---

### 2.6 DeleteAllApplicationPasswords 刪除全部應用程式密碼

#### 權限檢查

1. 必須已認證。
2. 擁有者可刪除自己的全部。
3. Administrator 可刪除任何用戶的全部。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| user_id | 必填。用戶必須存在，否則回傳 404。 |

#### 商業邏輯

- 一次性刪除目標用戶的所有應用程式密碼。
- 回傳 `{ "deleted": true, "count": N }`，其中 `N` 為被刪除的數量。
- 若用戶本來就沒有應用程式密碼，`count` 為 0 且仍視為成功。

#### 副作用

- 對每個被刪除的密碼觸發 `wp_delete_application_password` action。

---

### 2.7 IntrospectApplicationPassword 內省當前使用的應用程式密碼

#### 權限檢查

1. 必須已認證，且正在使用應用程式密碼進行認證。
2. 若使用其他認證方式（cookie、OAuth），回傳 404。

#### 輸入驗證

- 無額外參數。端點為 `GET /wp/v2/users/me/application-passwords/introspect`。

#### 商業邏輯

- 回傳當前正在用於認證的應用程式密碼之中繼資料。
- 可用於讓應用程式自行辨識「自己是哪一組密碼」。
- 回傳欄位與 GetApplicationPassword 相同，不包含密碼明文。

#### 副作用

- 無。

## 3. 回應格式

### 各 Context 包含欄位

| 欄位 | view | edit | embed |
|------|:----:|:----:|:-----:|
| uuid | V | V | V |
| app_id | V | V | - |
| name | V | V | V |
| created | V | V | - |
| last_used | V | V | - |
| last_ip | V | V | - |
| password | (1) | (1) | (1) |

**(1)** `password` 欄位**僅在 CreateApplicationPassword 的回應中出現一次**，之後的所有查詢、列表、更新操作永遠不包含此欄位。

### 建立操作回應（201 Created）

```json
{
  "uuid": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
  "app_id": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
  "name": "My App",
  "password": "xxxx xxxx xxxx xxxx xxxx xxxx",
  "created": "2026-01-01T10:00:00",
  "last_used": null,
  "last_ip": null
}
```

### 刪除單一操作回應

```json
{
  "deleted": true,
  "previous": {
    "uuid": "...",
    "app_id": "...",
    "name": "...",
    "created": "...",
    "last_used": "...",
    "last_ip": "..."
  }
}
```

### 刪除全部操作回應

```json
{
  "deleted": true,
  "count": 3
}
```

## 4. 與 Feature 規格的差異

| 項目 | WordPress Core 行為 | Feature 規格覆蓋狀況 |
|------|-------------------|-------------------|
| Introspect 端點 | `GET /wp/v2/users/me/application-passwords/introspect` 可查詢當前使用的密碼 | **未覆蓋**（無對應 feature 檔案） |
| 密碼 chunked 格式 | 回傳密碼以空格分段（如 `xxxx xxxx xxxx xxxx`） | **未覆蓋**（測試僅驗證 password 欄位存在，未驗證格式） |
| `app_id` 不可變更 | 更新時傳入 `app_id` 應被忽略或拒絕 | **未覆蓋**（更新測試僅涵蓋 `name` 欄位） |
| `name` 空白字元驗證 | name 不得全為空白字元 | **未覆蓋**（僅測試「未提供 name」的情境） |
| 刪除全部回應包含 count | 回應中 `count` 表示被刪除的數量 | **未覆蓋**（僅驗證 `deleted: true`，未驗證 `count`） |
| 刪除全部 — 無密碼時仍成功 | 用戶無應用程式密碼時刪除全部仍回傳成功（count=0） | **未覆蓋** |
| 非應用程式密碼認證時 Introspect 回傳 404 | 使用 cookie 或其他認證方式時 introspect 回傳 404 | **未覆蓋** |
| `last_used` / `last_ip` 自動更新 | 每次使用應用程式密碼認證時自動更新這兩個欄位 | **未覆蓋**（僅驗證欄位存在） |
| 刪除單一回應格式 | 回傳 `{ deleted: true, previous: {...} }` | 已覆蓋（驗證 `deleted: true`） |
| 列表無分頁機制 | 不支援 `per_page` / `page` 參數，回傳全部 | 已覆蓋（隱含：測試直接驗證回傳數量） |
| `embed` context 精簡欄位 | 僅包含 `uuid` 和 `name` | 已覆蓋 |
| `view` context 包含 `app_id` | view 下包含 `app_id`，embed 下不包含 | **未明確覆蓋**（embed 測試僅驗證有 uuid 和 name，未驗證排除 app_id） |
| Subscriber 可為自己建立 | Subscriber 有權限為自己操作應用程式密碼 | 已覆蓋 |
