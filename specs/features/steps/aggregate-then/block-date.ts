import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊的 date 應為 {string}', async function (this: CustomWorld, expectedDate: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const blockId = data.id as string;
  assert.ok(blockId, '查詢結果中沒有 id 欄位');

  const block = await this.prisma.post.findUnique({ where: { id: blockId } });
  assert.ok(block, `區塊 '${blockId}' 不存在`);
  assert.ok(block.publishedAt, `區塊的 date 為 null`);

  const actualDate = block.publishedAt.toISOString().replace(/\.\d{3}Z$/, 'Z');
  const normalizedExpected = new Date(expectedDate).toISOString().replace(/\.\d{3}Z$/, 'Z');
  assert.strictEqual(actualDate, normalizedExpected, `區塊的 date 應為 '${expectedDate}'，實際為 '${actualDate}'`);
});
