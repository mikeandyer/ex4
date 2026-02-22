import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  '文章 {string} 的 categories 不應包含 {string}',
  async function (this: CustomWorld, postIdRef: string, catRef: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const termId = this.ids.get(catRef) ?? catRef;

    const rel = await this.prisma.termRelationship.findUnique({
      where: { postId_termId: { postId, termId } },
    });
    assert.strictEqual(rel, null, `文章 ${postIdRef} 的 categories 不應包含 ${catRef}`);
  },
);
