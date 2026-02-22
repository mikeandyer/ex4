import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  /^文章 "([^"]+)" 的 sticky 應為 (true|false)$/,
  async function (this: CustomWorld, postIdRef: string, expected: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const post = await this.prisma.post.findUnique({ where: { id: postId } });
    assert.ok(post, `文章 ${postIdRef} 不存在`);
    const expectedBool = expected === 'true';
    assert.strictEqual(post.sticky, expectedBool, `sticky 預期 ${expected}，實際 ${post.sticky}`);
  },
);
