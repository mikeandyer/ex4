# Step Definition 組織規範

## 目的

確保 BDD Step Definition 檔案組織清晰、易於維護。

---

## 組織原則

- 一個 Step Pattern 對應一個模組檔案
- 使用目錄分類（`aggregate_given/`, `commands/`, `query/`, `aggregate_then/`, `readmodel_then/`, `common_then/`, `helpers/`）
- 語意化檔名（避免將所有 step 放在單一大雜燴檔案中）

---

## 目錄分類說明

| 目錄 | 用途 |
|------|------|
| `aggregate_given/` | Given: 建立 Aggregate 狀態 |
| `commands/` | When: 執行 Command |
| `query/` | When: 執行 Query |
| `aggregate_then/` | Then: 驗證 Aggregate 狀態 |
| `readmodel_then/` | Then: 驗證 ReadModel 結果 |
| `common_then/` | Then: 通用驗證（成功/失敗） |
| `helpers/` | 共用輔助函式 |

---

## 共用邏輯提取

當多個 step definition 出現重複邏輯時，應提取到 `helpers/` 目錄中的共用模組：

- **狀態映射**：將中文狀態映射為英文 enum 值
- **Context 操作**：統一管理測試上下文中的資料存取

---

## 匯入規範

所有 step 模組必須被匯入到主入口檔案，否則測試框架找不到 step definitions。

若不同目錄下有同名模組，需使用別名避免衝突。

---

## 檢查清單

- [ ] 一個 Step Pattern 對應一個模組檔案
- [ ] 使用目錄分類組織 step definitions
- [ ] 主入口檔案已匯入所有 step modules
- [ ] 同名模組使用別名避免衝突
- [ ] 共用邏輯已提取到 `helpers/`

---

> **Code Patterns**:
> - `tech-stacks/fastapi-python/step-definition-org.patterns.md` — Python Behave 實作範例
> - `tech-stacks/nextjs-typescript/step-definition-org.patterns.md` — Next.js Cucumber.js 實作範例
> - `tech-stacks/react-typescript/step-definition-org.patterns.md` — React Playwright-BDD 實作範例
