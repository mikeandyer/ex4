import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 筆修訂版本的日期應晚於第 {int} 筆修訂版本', async function (this: CustomWorld, laterNth: number, earlierNth: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const list = Array.isArray(data) ? data as unknown[] : (data.revisions as unknown[] ?? []);
  assert.ok(list.length >= Math.max(laterNth, earlierNth), `修訂版本數量不足`);
  const laterRevision = list[laterNth - 1] as Record<string, unknown>;
  const earlierRevision = list[earlierNth - 1] as Record<string, unknown>;
  const laterDate = new Date(laterRevision['date'] as string);
  const earlierDate = new Date(earlierRevision['date'] as string);
  assert.ok(
    laterDate > earlierDate,
    `第 ${laterNth} 筆修訂版本日期 ${laterDate.toISOString()} 應晚於第 ${earlierNth} 筆 ${earlierDate.toISOString()}`
  );
});
