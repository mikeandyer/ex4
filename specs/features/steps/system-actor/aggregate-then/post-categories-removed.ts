import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 categories 關聯應已移除', async function (this: CustomWorld, postIdRef: string) {
  const postId = this.ids.get(postIdRef) ?? postIdRef;
  const cats = await this.prisma.termRelationship.findMany({
    where: { postId, term: { taxonomy: 'CATEGORY' } },
  });
  assert.strictEqual(cats.length, 0, `文章 ${postIdRef} 的 categories 應已移除，但仍有 ${cats.length} 筆`);
});
