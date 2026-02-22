import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('系統中應不存在媒體 {string}', async function (this: CustomWorld, mediaId: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;
  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.strictEqual(post, null, `媒體 '${mediaId}' 應不存在，但在資料庫中找到了`);
});
