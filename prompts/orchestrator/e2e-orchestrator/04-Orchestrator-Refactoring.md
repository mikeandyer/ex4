# TDD 重構階段（Orchestrator Version）

## 目標

在保持測試通過（綠燈）的前提下，改善 Orchestrator 的程式碼品質。

---

## 重構流程

```
1. 執行測試，確認目前是綠燈
   → behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
2. 識別一個小的重構點
3. 執行重構
4. 執行測試，確認仍是綠燈
5. 若失敗，立即回滾
6. 重複步驟 2-5
```

---

## Orchestrator 常見重構點

### 1. Orchestrator Service 內部
- 提取共用的錯誤處理邏輯
- 改善 `current_step` 追蹤方式
- 如果 Feature File 描述指定了特定編排機制（如 Celery、Temporal），確認實作符合

### 2. Bridge Step Definitions
- 提取共用的 `context.ids[name]` → ID 查找邏輯為 helper function
- 確認錯誤訊息清晰一致

### 3. environment.py 接線
- 確認 Orchestrator Service 的依賴注入清晰
- 整理 import 順序

---

## 核心原則

### 1. 測試保護原則
每次重構後立即執行測試，確保全部通過。若失敗則立即回滾。

### 2. 小步前進原則
一次只做一個小重構，避免一次改動過多。

### 3. 不強行重構原則
只在真正有改善空間時才重構。程式碼已清晰簡潔時保持原樣，遵循 YAGNI 原則。

### 4. 清除測試 Warnings
盡可能清除所有測試 warnings，保持測試輸出乾淨。

---

## 遵守規範

重構時**嚴格遵守** `prompts/rules/` 底下的每一條規範。

---

## 重構檢查清單

### 流程
- [ ] 重構前測試是綠燈
- [ ] 每次小重構後執行測試
- [ ] 重構後測試仍是綠燈
- [ ] 所有測試 warnings 已清除

### 規範遵守
- [ ] 嚴格遵守 `prompts/rules/` 底下的每一條規範

---

## 重構原則總結

**應該做：**
- 在測試保護下進行重構
- 小步前進，一次一個重構點
- 嚴格遵守各項規範

**不應該做：**
- 沒有測試保護就重構
- 一次改動過多
- 違反任何規範
- 強行重構已經清晰的程式碼

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
