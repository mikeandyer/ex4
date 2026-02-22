import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  '文章 {string} 的 featured_media 應為 {int}',
  async function (this: CustomWorld, postIdRef: string, expected: number) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const post = await this.prisma.post.findUnique({ where: { id: postId } });
    assert.ok(post, `文章 ${postIdRef} 不存在`);
    const actual = post.featuredMediaId ? 1 : 0;
    assert.strictEqual(actual, expected, `featured_media 預期 ${expected}，實際 ${actual}`);
  },
);
