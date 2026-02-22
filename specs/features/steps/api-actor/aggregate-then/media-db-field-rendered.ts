import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const fieldMap: Record<string, string> = {
  title: 'title',
  caption: 'excerpt',
  description: 'content',
};

Then('媒體 {string} 的 {word} rendered 應為 {string}', async function (this: CustomWorld, mediaId: string, field: string, expected: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;
  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `找不到媒體 '${mediaId}'`);
  const prismaField = fieldMap[field] ?? field;
  const actual = (post as Record<string, unknown>)[prismaField];
  assert.strictEqual(String(actual ?? ''), expected, `媒體 '${mediaId}' 的 ${field} rendered 應為 '${expected}'，實際為 '${actual}'`);
});
