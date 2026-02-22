import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

const STATUS_MAP: Record<string, string> = {
  draft: 'DRAFT',
  publish: 'PUBLISH',
  future: 'FUTURE',
  pending: 'PENDING',
  private: 'PRIVATE',
  trash: 'TRASH',
};

Given('系統中有範本 {string}，id {string}，area {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const slug = (param2 ?? param1).toLowerCase().replace(/\s+/g, '-');
  const status = (STATUS_MAP['draft'] ?? 'DRAFT') as any;
  const data = { title: param2 ?? 'Template', slug, status, content: '' };
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: data,
    create: { id: explicitId, authorId, ...data, type: 'WP_TEMPLATE', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  await this.prisma.postMeta.upsert({
    where: { postId_metaKey: { postId: post.id, metaKey: '_wp_template_area' } },
    update: { metaValue: param3 ?? 'uncategorized' },
    create: { postId: post.id, metaKey: '_wp_template_area', metaValue: param3 ?? 'uncategorized' },
  });
  this.ids.set(param1, post.id);
});
