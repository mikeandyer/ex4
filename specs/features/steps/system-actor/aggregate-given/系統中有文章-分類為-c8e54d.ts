import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

function categoryRefToId(ref: string): string {
  const m = ref.match(/(\d+)$/);
  if (m) return `00000000-0000-0000-0000-${String(parseInt(m[1], 10)).padStart(12, '0')}`;
  return ref;
}

Given('系統中有文章 {string}，分類為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  let categoryId = this.ids.get(param2);
  if (!categoryId) {
    const termId = categoryRefToId(param2);
    const term = await this.prisma.term.upsert({
      where: { id: termId },
      update: {},
      create: { id: termId, name: param2, slug: param2.toLowerCase(), taxonomy: 'CATEGORY' },
    });
    categoryId = term.id;
    this.ids.set(param2, categoryId);
  }
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: 'Post', slug: param1.toLowerCase().replace(/\s+/g, '-') },
    create: {
      id: explicitId,
      authorId,
      title: 'Post',
      slug: param1.toLowerCase().replace(/\s+/g, '-'),
      type: 'POST',
      format: 'STANDARD',
      commentStatus: 'OPEN',
      pingStatus: 'OPEN',
    },
  });
  await this.prisma.termRelationship.upsert({
    where: { postId_termId: { postId: post.id, termId: categoryId } },
    update: {},
    create: { postId: post.id, termId: categoryId, sortOrder: 0 },
  });
  this.ids.set(param1, post.id);
});
