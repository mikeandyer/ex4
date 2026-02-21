import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊的 slug 應為 {string}', async function (this: CustomWorld, expectedSlug: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const blockId = data.id as string;
  assert.ok(blockId, '查詢結果中沒有 id 欄位');

  const block = await this.prisma.post.findUnique({ where: { id: blockId } });
  assert.ok(block, `區塊 '${blockId}' 不存在`);

  assert.strictEqual(block.slug, expectedSlug, `區塊的 slug 應為 '${expectedSlug}'，實際為 '${block.slug}'`);
});
