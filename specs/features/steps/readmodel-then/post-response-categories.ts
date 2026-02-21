import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章的 categories 應包含 {string}', async function (this: CustomWorld, categoryName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const categories = data.categories as number[];
  assert.ok(Array.isArray(categories), 'categories 應為陣列');
  const categoryId = this.ids.get(categoryName);
  assert.ok(categoryId, `找不到分類 "${categoryName}" 的 ID`);
  assert.ok(
    categories.map(String).includes(String(categoryId)),
    `categories 應包含 ${categoryId}，實際 [${categories}]`,
  );
});
