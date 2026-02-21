# Action Handler — Playwright + React + Vite Patterns

## Deferred Navigation

```typescript
When('...', async ({ page, world }, ...) => {
  await world.ensureNavigated();  // ← 第一次呼叫時導航，之後是 no-op
  // ... 實際操作
});
```

---

## 點擊按鈕/連結

```typescript
When(/^用戶點擊「(.+)」$/, async ({ page, world }, elementName: string) => {
  await world.ensureNavigated();

  const element = page.getByRole('button', { name: elementName })
    .or(page.getByRole('link', { name: elementName }))
    .or(page.getByText(elementName, { exact: true }));

  await element.click();
});
```

---

## 填入單一欄位

```typescript
When('用戶在「{string}」輸入 "{string}"', async ({ page, world }, fieldName: string, value: string) => {
  await world.ensureNavigated();

  const field = page.getByLabel(fieldName);
  await field.fill(value);
});
```

---

## 填入多欄位（Datatable）

```typescript
When('用戶填入以下資料：', async ({ page, world }, dataTable) => {
  await world.ensureNavigated();

  const data = dataTable.hashes()[0]; // 取第一行資料

  for (const [fieldName, value] of Object.entries(data)) {
    if (value === '') continue; // 空值代表不填
    const field = page.getByLabel(fieldName);
    await field.fill(value as string);
  }
});
```

---

## 提交表單

```typescript
When('用戶提交表單', async ({ page, world }) => {
  await world.ensureNavigated();

  const submitButton = page.getByRole('button', { name: /提交|送出|建立|確認/ });
  await submitButton.click();
});
```

---

## 選擇下拉選項

```typescript
When('用戶選擇「{string}」', async ({ page, world }, optionName: string) => {
  await world.ensureNavigated();

  await page.getByRole('combobox').selectOption({ label: optionName });
});
```

---

## Datatable 欄位名對應範例

```typescript
// "網站名稱" → page.getByLabel("網站名稱").fill("My Blog")
// "說明"     → page.getByLabel("說明").fill("A cozy blog")
// "產業"     → page.getByLabel("產業").fill("Food & Beverage") 或 selectOption
```

---

## 等待策略

```typescript
// ✅ 正確：只操作，不等待結果
await submitButton.click();

// ❌ 錯誤：在 Action 中等待結果
await submitButton.click();
await page.waitForSelector('.success-toast'); // 應該在 Then 中處理
```

---

## Import

```typescript
import { When } from '../../../fixtures/base.fixture';
```
