import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  /^文章 "([^"]+)" 的 (?!featured_media)(\w+) 應為 "([^"]+)"$/,
  async function (this: CustomWorld, postIdRef: string, field: string, expected: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const post = await this.prisma.post.findUnique({ where: { id: postId } });
    assert.ok(post, `文章 ${postIdRef} 不存在`);

    const fieldMap: Record<string, string> = {
      status: post.status,
      format: post.format,
      slug: post.slug,
      title: post.title,
      content: post.content ?? '',
      type: post.type,
    };
    const actual = fieldMap[field] ?? (post as Record<string, unknown>)[field];
    assert.strictEqual(String(actual), expected, `文章 ${field} 預期 "${expected}"，實際 "${actual}"`);
  },
);
