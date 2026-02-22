import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const formatMap: Record<string, string> = {
  'standard': 'STANDARD',
  'aside': 'ASIDE',
  'chat': 'CHAT',
  'gallery': 'GALLERY',
  'link': 'LINK',
  'image': 'IMAGE',
  'quote': 'QUOTE',
  'status': 'STATUS',
  'video': 'VIDEO',
  'audio': 'AUDIO',
};

Then('文章 {string} 的 format 應為 {string}', async function (this: CustomWorld, postId: string, expected: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  const expectedFormat = formatMap[expected] ?? expected;
  assert.strictEqual(post.format, expectedFormat, `文章 '${postId}' 的 format 應為 '${expectedFormat}'，實際為 '${post.format}'`);
});
