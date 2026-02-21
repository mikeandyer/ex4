import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, metaKey: string, expectedValue: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const blockId = data.id as string;
  assert.ok(blockId, '查詢結果中沒有 id 欄位');

  const meta = await this.prisma.postMeta.findFirst({
    where: { postId: blockId, metaKey },
  });
  assert.ok(meta, `區塊 '${blockId}' 沒有 meta key '${metaKey}'`);
  assert.strictEqual(meta.metaValue, expectedValue, `meta '${metaKey}' 應為 '${expectedValue}'，實際為 '${meta.metaValue}'`);
});
