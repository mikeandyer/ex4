import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('媒體 {string} 的 modified 應晚於建立時間', async function (this: CustomWorld, mediaId: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;
  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `找不到媒體 '${mediaId}'`);
  assert.ok(
    post.updatedAt.getTime() > post.createdAt.getTime(),
    `媒體 '${mediaId}' 的 updatedAt (${post.updatedAt.toISOString()}) 應晚於 createdAt (${post.createdAt.toISOString()})`
  );
});
