import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  '文章 {string} 的 featured_media 應為 {string}',
  async function (this: CustomWorld, postIdRef: string, expected: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const expectedId = this.ids.get(expected) ?? expected;

    const post = await this.prisma.post.findUnique({ where: { id: postId } });
    assert.ok(post, `文章 ${postIdRef} 不存在`);
    assert.strictEqual(post.featuredMediaId, expectedId, `featured_media 預期 "${expectedId}"，實際 "${post.featuredMediaId}"`);
  },
);
