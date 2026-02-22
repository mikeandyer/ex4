import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then(
  /^查詢結果應包含 (\d+) 筆(模式|頁面|文章|媒體|留言|導覽選單|選單項目|修訂版本|區塊|分類|標籤)$/,
  async function (this: CustomWorld, expectedCount: number, _entityType: string) {
    const result = this.lastResult as { items?: unknown[] } | null;
    if (!result) throw new Error('No query result (lastResult is null)');
    const items = Array.isArray(result) ? result : result.items ?? [];
    const actual = items.length;
    if (actual !== expectedCount) {
      throw new Error(`Expected ${expectedCount} items, got ${actual}`);
    }
  },
);
