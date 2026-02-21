import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 tags 應包含 {string}', async function (this: CustomWorld, postId: string, tagId: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const dbTermId = this.ids.get(tagId);
  if (!dbTermId) throw new Error(`找不到標籤 '${tagId}' 的 ID`);

  const post = await this.prisma.post.findUnique({
    where: { id: dbPostId },
    include: { termRelationships: { include: { term: true } } },
  });
  assert.ok(post, `文章 '${postId}' 不存在`);

  const tagIds = post.termRelationships
    .filter((r: { term: { taxonomy: string } }) => r.term.taxonomy === 'TAG')
    .map((r: { termId: string }) => r.termId);

  assert.ok(
    tagIds.includes(dbTermId),
    `文章 '${postId}' 的 tags 應包含 '${tagId}'，實際標籤 ID 為 [${tagIds.join(', ')}]`,
  );
});
