import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有文章類型 {string}，name {string}，hierarchical false，taxonomies [{string}, {string}]', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = (STATUS_MAP[(param2 ?? 'draft').toLowerCase()] ?? 'DRAFT') as any;
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param3 ?? 'Post', slug: (param3 ?? param1).toLowerCase().replace(/\\s+/g, '-'), status },
    create: { id: explicitId, authorId, title: param3 ?? 'Post', slug: (param3 ?? param1).toLowerCase().replace(/\\s+/g, '-'), status, type: 'POST', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(param1, post.id);

});
