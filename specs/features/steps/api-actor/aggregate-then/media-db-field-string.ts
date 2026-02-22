import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const fieldMap: Record<string, string> = {
  slug: 'slug',
  status: 'status',
  comment_status: 'commentStatus',
  ping_status: 'pingStatus',
  mime_type: 'mimeType',
  post: 'parentId',
};

// Fields stored as uppercase enums but compared lowercase
const lowercaseFields = new Set(['status', 'comment_status', 'ping_status']);

Then('媒體 {string} 的 {word} 應為 {string}', async function (this: CustomWorld, mediaId: string, field: string, expected: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;
  const post = await this.prisma.post.findUnique({
    where: { id: dbId },
    include: { meta: true },
  });
  assert.ok(post, `找不到媒體 '${mediaId}'`);
  const resolvedExpected = this.ids.get(expected) ?? expected;

  // alt_text is stored in PostMeta, not on the post model itself
  if (field === 'alt_text') {
    const altMeta = (post as any).meta?.find((m: any) => m.metaKey === '_wp_attachment_image_alt');
    const actual = altMeta?.metaValue ?? '';
    assert.strictEqual(actual, resolvedExpected, `媒體 '${mediaId}' 的 alt_text 應為 '${resolvedExpected}'，實際為 '${actual}'`);
    return;
  }

  const prismaField = fieldMap[field] ?? field;
  const actual = (post as Record<string, unknown>)[prismaField];
  // Enum fields stored uppercase but compared lowercase
  const actualStr = lowercaseFields.has(field) ? String(actual ?? '').toLowerCase() : String(actual ?? '');
  assert.strictEqual(actualStr, resolvedExpected, `媒體 '${mediaId}' 的 ${field} 應為 '${resolvedExpected}'，實際為 '${actual}'`);
});
