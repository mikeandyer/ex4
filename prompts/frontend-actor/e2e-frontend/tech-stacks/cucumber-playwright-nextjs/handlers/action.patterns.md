# Action Handler — Cucumber-js + Playwright + Next.js Patterns

## Deferred Navigation

```typescript
When('...', async function (this: CustomWorld, ...) {
  await this.ensureNavigated();  // ← 第一次呼叫時導航，之後是 no-op
  // ... 實際操作
});
```

---

## 點擊按鈕/連結

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When(/^用戶點擊「(.+)」$/, async function (this: CustomWorld, elementName: string) {
  await this.ensureNavigated();

  const element = this.page.getByRole('button', { name: elementName })
    .or(this.page.getByRole('link', { name: elementName }))
    .or(this.page.getByText(elementName, { exact: true }));

  await element.click();
});
```

---

## 填入單一欄位

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('用戶在「{string}」輸入 "{string}"', async function (this: CustomWorld, fieldName: string, value: string) {
  await this.ensureNavigated();

  const field = this.page.getByLabel(fieldName);
  await field.fill(value);
});
```

---

## 填入多欄位（Datatable）

```typescript
import { When } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('用戶填入以下資料：', async function (this: CustomWorld, dataTable: DataTable) {
  await this.ensureNavigated();

  const data = dataTable.hashes()[0]; // 取第一行資料

  for (const [fieldName, value] of Object.entries(data)) {
    if (value === '') continue; // 空值代表不填
    const field = this.page.getByLabel(fieldName);
    await field.fill(value as string);
  }
});
```

---

## 提交表單

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('用戶提交表單', async function (this: CustomWorld) {
  await this.ensureNavigated();

  const submitButton = this.page.getByRole('button', { name: /提交|送出|建立|確認/ });
  await submitButton.click();
});
```

---

## 選擇下拉選項

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('用戶選擇「{string}」', async function (this: CustomWorld, optionName: string) {
  await this.ensureNavigated();

  await this.page.getByRole('combobox').selectOption({ label: optionName });
});
```

---

## Datatable 欄位名對應範例

```typescript
// "網站名稱" → this.page.getByLabel("網站名稱").fill("My Blog")
// "說明"     → this.page.getByLabel("說明").fill("A cozy blog")
// "產業"     → this.page.getByLabel("產業").fill("Food & Beverage") 或 selectOption
```

---

## 等待策略

```typescript
// ✅ 正確：只操作，不等待結果
await submitButton.click();

// ❌ 錯誤：在 Action 中等待結果
await submitButton.click();
await this.page.waitForSelector('.success-toast'); // 應該在 Then 中處理
```

---

## Import

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
```
