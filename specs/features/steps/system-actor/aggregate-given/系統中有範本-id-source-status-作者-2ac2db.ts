import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有範本 {string}，id {string}，source {string}，status {string}，作者 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const slug = (param2 ?? param1).toLowerCase().replace(/\\s+/g, '-');
  const status = (STATUS_MAP[(paramNames.find((x)=>x==='status') ? param3 : 'draft').toLowerCase()] ?? 'DRAFT') as any;
  const data = { title: param2 ?? 'Template', slug, status, content: paramNames.includes('content') ? param4 ?? '' : '' };
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: data,
    create: { id: explicitId, authorId, ...data, type: 'WP_TEMPLATE', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  if (paramNames.includes('area') || p.includes('area')) await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_wp_template_area' } }, update: { metaValue: param3 ?? 'uncategorized' }, create: { postId: post.id, metaKey: '_wp_template_area', metaValue: param3 ?? 'uncategorized' } });
  this.ids.set(param1, post.id);

});
