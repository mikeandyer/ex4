import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 categories 應包含 {string}', async function (this: CustomWorld, postId: string, categoryId: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const dbTermId = this.ids.get(categoryId);
  if (!dbTermId) throw new Error(`找不到分類 '${categoryId}' 的 ID`);

  const post = await this.prisma.post.findUnique({
    where: { id: dbPostId },
    include: { termRelationships: { include: { term: true } } },
  });
  assert.ok(post, `文章 '${postId}' 不存在`);

  const categoryIds = post.termRelationships
    .filter((r: { term: { taxonomy: string } }) => r.term.taxonomy === 'CATEGORY')
    .map((r: { termId: string }) => r.termId);

  assert.ok(
    categoryIds.includes(dbTermId),
    `文章 '${postId}' 的 categories 應包含 '${categoryId}'，實際分類 ID 為 [${categoryIds.join(', ')}]`,
  );
});
