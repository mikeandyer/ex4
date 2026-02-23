import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有模板組件 {string}，id {string}，source {string}，area {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const compoundId = param2 ?? 'mytheme//part';
  const slugPart = compoundId.includes('//') ? compoundId.split('//')[1] ?? 'part' : compoundId;
  const themePart = compoundId.includes('//') ? compoundId.split('//')[0] ?? '' : '';
  const area = param4 ?? 'uncategorized';
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: compoundId, slug: slugPart, type: 'WP_TEMPLATE_PART' as any },
    create: {
      id: explicitId,
      authorId,
      title: compoundId,
      slug: slugPart,
      type: 'WP_TEMPLATE_PART' as any,
      format: 'STANDARD' as any,
      commentStatus: 'OPEN' as any,
      pingStatus: 'OPEN' as any,
    },
  });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_wp_template_id' } }, update: { metaValue: compoundId }, create: { postId: post.id, metaKey: '_wp_template_id', metaValue: compoundId } });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_template_theme' } }, update: { metaValue: themePart }, create: { postId: post.id, metaKey: '_template_theme', metaValue: themePart } });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_template_source' } }, update: { metaValue: param3 ?? 'custom' }, create: { postId: post.id, metaKey: '_template_source', metaValue: param3 ?? 'custom' } });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: 'area' } }, update: { metaValue: area }, create: { postId: post.id, metaKey: 'area', metaValue: area } });
  this.ids.set(param1, compoundId);
});
