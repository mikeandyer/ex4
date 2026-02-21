import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 categories 應為空陣列', async function (this: CustomWorld, postId: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({
    where: { id: dbPostId },
    include: { termRelationships: { include: { term: true } } },
  });
  assert.ok(post, `文章 '${postId}' 不存在`);

  const categories = post.termRelationships.filter((r: { term: { taxonomy: string } }) => r.term.taxonomy === 'CATEGORY');

  assert.strictEqual(
    categories.length,
    0,
    `文章 '${postId}' 的 categories 應為空陣列，但實際有 ${categories.length} 個分類`,
  );
});
