# Navigation Handler — Cucumber-js + Playwright + Next.js Patterns

## Deferred Navigation

```typescript
When('...', async function (this: CustomWorld, ...) {
  await this.ensureNavigated();  // ← 第一次呼叫時導航，之後是 no-op
  // ... 實際操作
});
```

---

## 基本導航

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

const routes: Record<string, string> = {
  '網站列表': '/websites',
  '建立網站': '/websites/new',
  '網站詳情': '/websites/:id',
  '方案定價': '/billing/pricing',
  '帳務總覽': '/billing',
  '網域列表': '/domains',
  '註冊網域': '/domains/new',
  '網域詳情': '/domains/:id',
};

When(/^用戶前往「(.+)」頁面$/, async function (this: CustomWorld, pageName: string) {
  await this.ensureNavigated();

  const path = routes[pageName];
  if (!path) throw new Error(`未知的頁面名稱: ${pageName}`);

  // 替換路徑中的動態參數
  let resolvedPath = path;
  if (resolvedPath.includes(':id') && this.lastCreatedId) {
    resolvedPath = resolvedPath.replace(':id', this.lastCreatedId);
  }

  await this.page.goto(`${this.baseUrl}${resolvedPath}`);
  await this.page.waitForLoadState('networkidle');
});
```

---

## 導航後等待

```typescript
// ✅ 正確：等待頁面穩定
await this.page.goto(`${this.baseUrl}${path}`);
await this.page.waitForLoadState('networkidle');

// ❌ 錯誤：不等待
await this.page.goto(`${this.baseUrl}${path}`);
// 後續操作可能因頁面未載入完成而失敗
```

---

## 不驗證結果

```typescript
// ✅ 正確：只導航
await this.page.goto(`${this.baseUrl}${path}`);

// ❌ 錯誤：在 Navigation 中驗證
await this.page.goto(`${this.baseUrl}${path}`);
await expect(this.page.getByText('建立網站')).toBeVisible(); // 應在 Then 中
```

---

## Import

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
```
