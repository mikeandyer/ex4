import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^區塊 "([^"]*)" 的 content 的 protected 應為 (true|false)$/, async function (this: CustomWorld, blockId: string, expected: string) {
  const dbId = this.ids.get(blockId);
  assert.ok(dbId, `找不到區塊 '${blockId}' 的 ID`);

  const block = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(block, `區塊 '${blockId}' 不存在`);

  const isProtected = block.password != null && block.password !== '';
  const expectedBool = expected === 'true';
  assert.strictEqual(isProtected, expectedBool, `區塊 '${blockId}' 的 content protected 應為 ${expected}，實際為 ${isProtected}`);
});
