import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'draft',
  '待審': 'pending',
  '已發布': 'publish',
  '私密': 'private',
  '排程': 'future',
  '回收桶': 'trash',
};

Then('文章的狀態應為 {string}', async function (this: CustomWorld, expectedStatus: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const mapped = (statusMap[expectedStatus] ?? expectedStatus).toLowerCase();
  assert.strictEqual(data.status, mapped, `文章狀態不正確：預期 ${mapped}，實際 ${data.status}`);
});
