# TDD 綠燈階段：讓前端 E2E 測試通過 (Playwright-BDD Version)

## 目標

在 TDD 紅燈階段已經寫好前端 E2E 測試並確認失敗。現在進入綠燈階段：

**寫最少的 React 程式碼讓測試通過，實作 UI 組件，不斷 trial-and-error 直到所有測試變綠。**

---

## 前置檢查：一致性對齊分析（不可跳過）

在寫任何實作程式碼之前，必須先確認所有規格來源 100% 對齊。

━━━━━━━━━━━━━━━━━━━━
### 【強制原則】
━━━━━━━━━━━━━━━━━━━━

1. **紅燈確認**：所有非 `@ignore` 的測試必須 100% 失敗，任何 PASSED 都是異常
2. **`${API_SPECS_PATH}`** 是 API mock 回應格式的 Single Source of Truth
3. **`${SITEMAP_SPECS_PATH}`** 是頁面路由的 Single Source of Truth
4. **只有分析結論為 GO 時，才可開始實作綠燈程式碼**
5. **NO-GO 時，嚴禁開始實作**

━━━━━━━━━━━━━━━━━━━━
### 第零階段：紅燈確認（Red-Light Confirmation）
━━━━━━━━━━━━━━━━━━━━

執行所有非 `@ignore` 的測試，確認 100% 失敗。

**執行指令**：
```bash
npx bddgen && npx playwright test
```

**GO 條件**：
- ✅ 所有測試都是 FAILED（100% 失敗率）
- ✅ 失敗原因合理（Element not found / Timeout，而非 syntax error）

**NO-GO 條件**：
- ❌ 任何測試 PASSED → 調查原因
- ❌ 失敗原因不合理（import error, config error）→ 修正基礎設施

━━━━━━━━━━━━━━━━━━━━
### 第一階段：api.yml × Step Definitions × sitemap.yml 一致性檢查
━━━━━━━━━━━━━━━━━━━━

| 檢查項目 | 說明 |
|----------|------|
| API mock URLs | Step Definition 的 page.route() URL pattern 是否對齊 api.yml？ |
| Mock response 結構 | Mock JSON 是否對齊 api.yml response schema？ |
| 頁面路由 | page.goto() URL 是否對齊 sitemap.yml？ |

GO / NO-GO 決策後才可開始實作。

---

## 核心原則

### 0. 測試驅動開發的鐵律

**必須透過執行自動化測試來驗證實作是否完成，絕不猜測。**

- ✅ **每完成一個步驟，立即執行測試**
- ✅ **無需詢問使用者，直接下達 playwright 指令**
- ✅ **根據測試結果決定下一步行動**
- ❌ **絕不假設測試會通過**
- ❌ **絕不詢問「測試通過了嗎？」**

**測試執行策略**：

```bash
# 開發階段：執行特定 feature 的測試（快速迭代）
npx bddgen && npx playwright test --grep "create-website"

# 完成階段：執行所有測試（總回歸測試）
npx bddgen && npx playwright test
```

### 1. 最小增量開發原則

只寫讓測試通過所需的最少 React 程式碼，不要多做。

```tsx
// ❌ 做太多了（測試沒要求）
function CreateWebsitePage() {
  return (
    <div>
      <AnimatedHeader />           {/* 沒測試 */}
      <CreateWebsiteForm />
      <RecommendedTemplates />     {/* 沒測試 */}
      <Footer />                   {/* 沒測試 */}
    </div>
  );
}

// ✅ 剛好夠（只實作測試要求的）
function CreateWebsitePage() {
  return (
    <div>
      <CreateWebsiteForm />
    </div>
  );
}
```

### 2. Trial-and-Error 流程

**核心流程**：測試 → 看錯誤 → 修正 → 再測試（循環直到通過）

```
開發循環（快速迭代）：
1. 執行特定測試 → npx bddgen && npx playwright test --grep "xxx"
2. 看錯誤訊息 → 理解失敗原因
3. 寫最少的 React 程式碼修正這個錯誤
4. 再次執行測試
5. 還有錯誤？回到步驟 2
6. 特定測試通過？進入完成驗證

完成驗證（回歸測試）：
7. 執行所有測試 → npx bddgen && npx playwright test
8. 所有測試通過？✅ 完成綠燈！
9. 有測試失敗？回到步驟 2
```

---

## 實作流程

按照測試錯誤訊息逐步實作：

### 常見錯誤修復

#### Element not found / Timeout
**原因**：React 組件未 render 預期的 UI 元素
**修復**：
1. 在對應的 React 組件中添加 UI 元素
2. 確保 element 的 text、role、testId 與 Step Definition 的 locator 一致

#### Text mismatch
**原因**：React 組件 render 了元素，但文字內容不一致
**修復**：
1. 確認 API mock 回傳的資料正確
2. 確認 React 組件正確綁定資料到 UI

#### Navigation error
**原因**：路由未正確設定
**修復**：
1. 確認 React Router 的路由定義對齊 `${SITEMAP_SPECS_PATH}`
2. 確認 navigate() 的目標路徑正確

#### API call not intercepted
**原因**：React 組件發出了非預期的 API 呼叫
**修復**：
1. 確認 mock 的 URL pattern 對齊 api.yml
2. 確認 React 組件使用正確的 API endpoint

---

## 完成條件

**完成驗證（必須）**：
- ✅ **執行總回歸測試 `npx bddgen && npx playwright test`**
- ✅ **所有非 `@ignore` 的測試通過（綠燈 🟢）**
- ✅ 沒有破壞既有功能
- ✅ React 組件程式碼簡單直接

**不需要**：
- ❌ 程式碼優雅（留給重構階段）
- ❌ 完美的 CSS styling（測試不驗證外觀）
- ❌ 效能優化（留給重構階段）
- ❌ 額外的 UI 功能（測試沒要求就不做）

---

## 記住

1. **測試驅動你** - 看測試錯誤決定下一步要實作什麼 React 組件
2. **最小實作** - 只寫通過測試需要的 React 程式碼
3. **Trial-and-Error** - 執行測試 → 看錯誤 → 修正 → 再執行，不斷循環
4. **自動執行測試** - 每次修改後立即執行測試，無需詢問使用者
5. **根據實際結果行動** - 依據 Playwright 的輸出決定下一步

完成綠燈後，進入重構階段 ♻️
