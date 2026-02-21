# Visual-Then Handler — Cucumber-js + Playwright + Next.js Patterns

## Deferred Navigation

```typescript
Then('...', async function (this: CustomWorld, ...) {
  await this.ensureNavigated();  // ← 第一次呼叫時導航，之後是 no-op
  // ... 斷言
});
```

---

## 驗證文字可見

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then('頁面應顯示 {string}', async function (this: CustomWorld, text: string) {
  await this.ensureNavigated();

  await expect(this.page.getByText(text)).toBeVisible();
});
```

---

## 驗證元素可見

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

/**
 * 特殊元素映射：
 *   進度條 → progressbar role
 *   確認對話框 → dialog role
 *   其他 → heading / button / text
 */
Then(/^「(.+)」應可見$/, async function (this: CustomWorld, elementName: string) {
  await this.ensureNavigated();

  const elementMap: Record<string, () => import('playwright').Locator> = {
    '進度條': () => this.page.getByRole('progressbar'),
    '確認對話框': () => this.page.getByRole('dialog'),
  };

  const locatorFn = elementMap[elementName];
  if (locatorFn) {
    await expect(locatorFn()).toBeVisible();
  } else {
    const element = this.page.getByRole('heading', { name: elementName })
      .or(this.page.getByRole('button', { name: elementName }))
      .or(this.page.getByText(elementName));
    await expect(element).toBeVisible();
  }
});
```

---

## 驗證元素不可見

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then(/^「(.+)」應不可見$/, async function (this: CustomWorld, elementName: string) {
  await this.ensureNavigated();

  const elementMap: Record<string, () => import('playwright').Locator> = {
    '進度條': () => this.page.getByRole('progressbar'),
    '確認對話框': () => this.page.getByRole('dialog'),
  };

  const locatorFn = elementMap[elementName];
  if (locatorFn) {
    await expect(locatorFn()).not.toBeVisible();
  } else {
    const element = this.page.getByText(elementName);
    await expect(element).not.toBeVisible();
  }
});
```

---

## 驗證列表/表格資料（Datatable）

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Then(/^頁面應顯示以下(.+)：$/, async function (this: CustomWorld, _resource: string, dataTable: DataTable) {
  await this.ensureNavigated();

  const expectedRows = dataTable.hashes();

  for (const row of expectedRows) {
    for (const [_field, value] of Object.entries(row)) {
      if (!value) continue;
      await expect(this.page.getByText(String(value), { exact: true }).first()).toBeVisible();
    }
  }
});
```

---

## 驗證載入狀態

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then('應顯示載入狀態', async function (this: CustomWorld) {
  await this.ensureNavigated();

  const loading = this.page.getByRole('progressbar')
    .or(this.page.getByText(/載入中|Loading/));

  await expect(loading).toBeVisible();
});
```

---

## 驗證空狀態

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then('應顯示空狀態提示', async function (this: CustomWorld) {
  await this.ensureNavigated();

  const emptyState = this.page.getByText(/沒有資料|尚無|No data|Empty/);
  await expect(emptyState).toBeVisible();
});
```

---

## 驗證欄位錯誤

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then(/^「(.+)」應顯示錯誤 "(.+)"$/, async function (this: CustomWorld, fieldName: string, errorMessage: string) {
  await this.ensureNavigated();

  const field = this.page.getByLabel(fieldName);
  const errorId = await field.getAttribute('aria-describedby').catch(() => null);

  if (errorId) {
    const error = this.page.locator(`#${errorId}`);
    await expect(error).toHaveText(errorMessage);
  } else {
    await expect(this.page.getByText(errorMessage)).toBeVisible();
  }
});
```

---

## 驗證按鈕狀態

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';

Then(/^「(.+)」應為 "(.+)"$/, async function (this: CustomWorld, buttonName: string, state: string) {
  await this.ensureNavigated();

  const button = this.page.getByRole('button', { name: buttonName });

  switch (state) {
    case '停用':
    case 'disabled':
      await expect(button).toBeDisabled();
      break;
    case '啟用':
    case 'enabled':
      await expect(button).toBeEnabled();
      break;
    default:
      throw new Error(`未知的按鈕狀態: ${state}`);
  }
});
```

---

## 元素映射表

```typescript
const elementMap: Record<string, () => Locator> = {
  '進度條': () => this.page.getByRole('progressbar'),
  '確認對話框': () => this.page.getByRole('dialog'),
};
```

---

## 斷言策略

```typescript
// ✅ 正確：使用 expect（有 auto-waiting）
await expect(this.page.getByText('My Blog')).toBeVisible();

// ❌ 錯誤：使用 assert（沒有 retry）
const text = await this.page.getByText('My Blog').textContent();
assert(text !== null);
```

---

## Import

```typescript
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
```
