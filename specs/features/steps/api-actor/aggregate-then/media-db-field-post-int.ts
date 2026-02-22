import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('媒體 {string} 的 post 應為 {int}', async function (this: CustomWorld, mediaId: string, expected: number) {
  const dbId = this.ids.get(mediaId) ?? mediaId;
  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `找不到媒體 '${mediaId}'`);
  if (expected === 0) {
    assert.strictEqual(post.parentId, null, `媒體 '${mediaId}' 的 post 應為 0（null），實際為 '${post.parentId}'`);
  } else {
    assert.ok(post.parentId !== null, `媒體 '${mediaId}' 的 post 應不為空（expected ${expected}），但 parentId 為 null`);
  }
});
