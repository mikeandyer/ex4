import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有模板組件 {string}，id {string}，source {string}，area {string}，status {string}，作者 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string, param6: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const area = paramNames.includes('area') ? param3 ?? 'uncategorized' : 'uncategorized';
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param2 ?? 'Part', slug: (param2 ?? 'part').toLowerCase().replace(/\\s+/g, '-'), content: param4 ?? '' },
    create: { id: explicitId, authorId, title: param2 ?? 'Part', slug: (param2 ?? 'part').toLowerCase().replace(/\\s+/g, '-'), type: 'WP_TEMPLATE_PART', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', content: param4 ?? '' },
  });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_wp_template_part_area' } }, update: { metaValue: area }, create: { postId: post.id, metaKey: '_wp_template_part_area', metaValue: area } });
  this.ids.set(param1, post.id);

});
