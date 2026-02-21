import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊的狀態應為 {string}', async function (this: CustomWorld, expectedStatus: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const blockId = data.id as string;
  assert.ok(blockId, '查詢結果中沒有 id 欄位');

  const block = await this.prisma.post.findUnique({ where: { id: blockId } });
  assert.ok(block, `區塊 '${blockId}' 不存在`);

  assert.strictEqual(block.status, expectedStatus, `區塊的狀態應為 '${expectedStatus}'，實際為 '${block.status}'`);
});
