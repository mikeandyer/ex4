# State-Then Handler — Playwright + React + Vite Patterns

## Deferred Navigation

```typescript
Then('...', async ({ page, world }, ...) => {
  await world.ensureNavigated();  // ← 第一次呼叫時導航，之後是 no-op
  // ... 斷言
});
```

---

## 驗證 URL

```typescript
import { Then } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';

Then('URL 應為 {string}', async ({ page, world }, path: string) => {
  await world.ensureNavigated();

  await expect(page).toHaveURL(path);
});
```

---

## 驗證 URL（含動態參數）

若 URL 包含動態 ID，使用正則表達式：

```typescript
Then('URL 應為 {string}', async ({ page, world }, path: string) => {
  await world.ensureNavigated();

  if (path.includes(':id')) {
    // 將 :id 轉為正則
    const pattern = new RegExp(path.replace(':id', '[\\w-]+'));
    await expect(page).toHaveURL(pattern);
  } else {
    await expect(page).toHaveURL(path);
  }
});
```

---

## URL 斷言策略

```typescript
// ✅ 正確：使用 expect（有 auto-waiting）
await expect(page).toHaveURL('/websites/123');

// ❌ 錯誤：直接取 URL 比較（沒有 retry）
const url = page.url();
assert(url === '/websites/123');
```

---

## Import

```typescript
import { Then } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';
```
