import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('媒體 {string} 的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, mediaId: string, metaKey: string, expected: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;
  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId: dbId, metaKey } },
  });
  assert.ok(meta, `媒體 '${mediaId}' 不存在 meta key '${metaKey}'`);
  assert.strictEqual(meta.metaValue, expected, `媒體 '${mediaId}' 的 meta '${metaKey}' 應為 '${expected}'，實際為 '${meta.metaValue}'`);
});
