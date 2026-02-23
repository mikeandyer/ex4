import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有範本 {string}，id {string}，source {string}，title {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const compoundId = param2 ?? 'mytheme//index';
  const slug = compoundId.includes('//') ? compoundId.split('//')[1] ?? 'index' : compoundId;
  const theme = compoundId.includes('//') ? compoundId.split('//')[0] ?? '' : '';
  const data = { title: param4 ?? compoundId, slug, status: 'PUBLISH' as any, content: '' };
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: data,
    create: { id: explicitId, authorId, ...data, type: 'WP_TEMPLATE' as any, format: 'STANDARD' as any, commentStatus: 'OPEN' as any, pingStatus: 'OPEN' as any },
  });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_wp_template_id' } }, update: { metaValue: compoundId }, create: { postId: post.id, metaKey: '_wp_template_id', metaValue: compoundId } });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_template_theme' } }, update: { metaValue: theme }, create: { postId: post.id, metaKey: '_template_theme', metaValue: theme } });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_template_source' } }, update: { metaValue: param3 ?? 'custom' }, create: { postId: post.id, metaKey: '_template_source', metaValue: param3 ?? 'custom' } });
  this.ids.set(param1, compoundId);
});
