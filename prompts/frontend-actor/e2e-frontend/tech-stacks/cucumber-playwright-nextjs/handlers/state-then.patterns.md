# State-Then Handler — Cucumber-js + Playwright + Next.js Patterns

## Deferred Navigation

```typescript
Then('...', async function (this: CustomWorld, ...) {
  await this.ensureNavigated();  // ← 第一次呼叫時導航，之後是 no-op
  // ... 斷言
});
```

---

## 驗證 URL

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then('URL 應為 {string}', async function (this: CustomWorld, path: string) {
  await this.ensureNavigated();

  await expect(this.page).toHaveURL(path);
});
```

---

## 驗證 URL（含動態參數）

若 URL 包含動態 ID，使用正則表達式：

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then('URL 應為 {string}', async function (this: CustomWorld, path: string) {
  await this.ensureNavigated();

  if (path.includes(':id')) {
    // 將 :id 轉為正則
    const pattern = new RegExp(path.replace(':id', '[\\w-]+'));
    await expect(this.page).toHaveURL(pattern);
  } else {
    await expect(this.page).toHaveURL(path);
  }
});
```

---

## URL 斷言策略

```typescript
// ✅ 正確：使用 expect（有 auto-waiting）
await expect(this.page).toHaveURL('/websites/123');

// ❌ 錯誤：直接取 URL 比較（沒有 retry）
const url = this.page.url();
assert(url === '/websites/123');
```

---

## Import

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
```
