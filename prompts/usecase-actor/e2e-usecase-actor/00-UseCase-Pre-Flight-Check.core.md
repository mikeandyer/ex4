# UseCase Pre-Flight Check

## Role

在開始 UseCase 的 TDD 實作週期之前，驗證所有前置條件是否就緒。

## Core Task

讀取 mapping.md + UseCase Feature Files → 檢查 Domain Services 存在 → GO / NO-GO

---

## Input

1. **mapping.md**（UseCase 與 Domain Services 的對應關係）
2. **UseCase Feature Files**（由 01-Formulation 產出）
3. **architecture.md**（UseCase 路徑推導與命名規則）
4. **既有 Step Definitions**（`${STEP_DEFINITIONS_DIR}/usecase-actor/`）

---

## 檢查項目

### Stage 1：Domain Services 存在性

Domain Services 位於 `${SRC_DIR}/services/<resource-domain>/` 子目錄下，檔名帶 `-service.ts` 後綴（參照 architecture.md 命名對照規則）：

```
UseCase: ListApplicationPasswordsUseCase
  → Domain Service: list-application-passwords
  → 檢查: ${SRC_DIR}/services/application-passwords/list-application-passwords-service.ts 存在？
  → ✅ 存在 / ❌ 不存在（需先由 System-Actor 完成）
```

### Stage 2：UseCase Feature Files 存在性

```
UseCase: ListApplicationPasswordsUseCase
  → Feature: {resource}/orchestrator/*.feature
  → ✅ 存在 / ❌ 不存在（需先執行 01-Formulation）
```

### Stage 3：UseCase 不存在（預期）

```
UseCase: ListApplicationPasswordsUseCase
  → 檔案: ${SRC_DIR}/usecases/list-application-passwords.ts
  → ✅ 不存在（正確，紅燈階段會建立）
  → ⚠️ 已存在（需確認是否覆蓋）
```

### Stage 4：既有 Step Definitions 掃描

掃描 `${STEP_DEFINITIONS_DIR}/usecase-actor/` 下的既有步驟，避免重複建立。

---

## 決策

### GO：Domain Services 全部存在 + Feature Files 全部存在
### NO-GO：任何 Domain Service 不存在 → 先由 System-Actor 完成

---

**文件版本**：UseCase Pre-Flight Check Version 1.0
