# Result Handler — Playwright + React + Vite Patterns

## Deferred Navigation

```typescript
Then('...', async ({ page, world }, ...) => {
  await world.ensureNavigated();  // ← 第一次呼叫時導航，之後是 no-op
  // ... 斷言
});
```

---

## 驗證 Toast 通知

```typescript
import { Then } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';

Then('應顯示提示 {string}', async ({ page, world }, message: string) => {
  await world.ensureNavigated();

  // Toast 通常使用 role="alert" 或 role="status"
  const toast = page.getByRole('alert')
    .or(page.getByRole('status'));

  await expect(toast).toContainText(message);
});
```

---

## 驗證錯誤訊息

```typescript
import { Then } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';

Then('應顯示錯誤 {string}', async ({ page, world }, message: string) => {
  await world.ensureNavigated();

  // 錯誤訊息可能是 toast、inline error、或 alert
  const error = page.getByRole('alert')
    .or(page.getByText(message));

  await expect(error).toBeVisible();
  await expect(error).toContainText(message);
});
```

---

## 驗證頁面跳轉

```typescript
import { Then } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';

Then(/^用戶應被導向「(.+)」頁面$/, async ({ page, world }, pageName: string) => {
  await world.ensureNavigated();

  const routes: Record<string, string> = {
    '網站列表': '/websites',
    '建立網站': '/websites/new',
    '網站詳情': '/websites/',
    '方案定價': '/billing/pricing',
    '帳務總覽': '/billing',
    '網域列表': '/domains',
    '註冊網域': '/domains/new',
    '網域詳情': '/domains/',
  };

  const path = routes[pageName];
  if (!path) throw new Error(`未知的頁面名稱: ${pageName}`);

  // 動態頁面使用 regex 避免匹配 ID
  const dynamicPages: Record<string, RegExp> = {
    '網站詳情': /\/websites\/(?!new)[^/]+/,
    '網域詳情': /\/domains\/(?!new)[^/]+/,
  };

  if (dynamicPages[pageName]) {
    await expect(page).toHaveURL(dynamicPages[pageName]);
  } else {
    await expect(page).toHaveURL(path);
  }
});
```

---

## 驗證外部重新導向

```typescript
import { Then, type BddWorld } from '../../../fixtures/base.fixture';
import { expect, type Page } from '@playwright/test';

/**
 * 外部 URL 已在 mock_api_response 步驟中用 page.route() 攔截，
 * 避免實際導航到外部網站。驗證瀏覽器 URL 已變更為目標 URL。
 */
Then(/^用戶應被導向外部(.+) "(.+)"$/, async ({ page }: { page: Page; world: BddWorld }, _pageName: string, url: string) => {
  await expect(page).toHaveURL(url);
});
```

---

## URL 驗證策略

```typescript
// ✅ 正確：expect 有 auto-waiting
await expect(page).toHaveURL('/websites');

// ❌ 錯誤：直接比較 URL（可能跳轉尚未完成）
const url = page.url();
assert(url.includes('/websites'));
```

---

## ARIA Role 定位

```typescript
// ✅ 正確：使用 ARIA role
page.getByRole('alert');

// ❌ 避免：CSS selector
page.locator('.toast-success');
```

---

## Import

```typescript
import { Then } from '../../../fixtures/base.fixture';
import { expect } from '@playwright/test';
```
