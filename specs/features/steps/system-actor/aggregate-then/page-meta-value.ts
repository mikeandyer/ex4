import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面 {string} 的 meta {string} 應為 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const pageId = this.ids.get(param1) ?? param1;
  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId: pageId, metaKey: param2 } },
  });
  assert.ok(meta, `頁面 ${param1} 的 meta ${param2} 不存在`);
  assert.strictEqual(meta.metaValue, param3, `頁面 ${param1} 的 meta ${param2} 應為 "${param3}"，實際為 "${meta.metaValue}"`);
});
