import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  '文章 {string} 的 tags 應包含 {string}',
  async function (this: CustomWorld, postIdRef: string, tagRef: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const termId = this.ids.get(tagRef) ?? tagRef;

    const rel = await this.prisma.termRelationship.findUnique({
      where: { postId_termId: { postId, termId } },
      include: { term: true },
    });
    assert.ok(rel && rel.term.taxonomy === 'TAG', `文章 ${postIdRef} 的 tags 應包含 ${tagRef}`);
  },
);
