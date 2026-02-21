import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const blockId = data.id as string;
  assert.ok(blockId, '查詢結果中沒有 id 欄位');

  const expectedAuthorId = this.ids.get(userName);
  assert.ok(expectedAuthorId, `找不到用戶 '${userName}' 的 ID`);

  const block = await this.prisma.post.findUnique({ where: { id: blockId } });
  assert.ok(block, `區塊 '${blockId}' 不存在`);

  assert.strictEqual(block.authorId, expectedAuthorId, `區塊的 author 應為 '${expectedAuthorId}'，實際為 '${block.authorId}'`);
});
