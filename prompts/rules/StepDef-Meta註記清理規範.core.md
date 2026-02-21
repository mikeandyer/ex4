# Meta 註記清理規範

## 目的

移除開發過程中的臨時註記，保持程式碼乾淨。

---

## 刪除的內容

- `# TODO: [事件風暴部位: ...]`
- `# TODO: 參考 xxx-Handler.md 實作`
- `# [生成參考 Prompt: ...]`
- 其他開發過程中的臨時標記

---

## 保留的內容

- 必要的業務邏輯註解
- 必要的技術註解（如解釋複雜邏輯）

---

## 檢查清單

- [ ] 所有 `TODO: [事件風暴部位: ...]` 已刪除
- [ ] 所有 `TODO: 參考 xxx-Handler.md 實作` 已刪除
- [ ] 所有 `[生成參考 Prompt: ...]` 已刪除
- [ ] 必要的業務邏輯註解已保留

---

> **Code Patterns**:
> - `tech-stacks/fastapi-python/stepdef-meta-cleanup.patterns.md` — Python Behave 清理範例
> - `tech-stacks/nextjs-typescript/stepdef-meta-cleanup.patterns.md` — Next.js Cucumber.js 清理範例
> - `tech-stacks/react-typescript/stepdef-meta-cleanup.patterns.md` — React Playwright-BDD 清理範例
