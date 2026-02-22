import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('媒體 {string} 的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, mediaId: string, authorName: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;
  const authorDbId = this.ids.get(authorName);
  assert.ok(authorDbId, `找不到用戶 '${authorName}' 的 ID，請先建立用戶`);
  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `找不到媒體 '${mediaId}'`);
  assert.strictEqual(post.authorId, authorDbId, `媒體 '${mediaId}' 的 authorId 應為用戶 '${authorName}' 的 ID (${authorDbId})，實際為 '${post.authorId}'`);
});
