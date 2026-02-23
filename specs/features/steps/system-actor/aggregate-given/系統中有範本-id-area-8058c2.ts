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
  const compoundId = param2 ?? 'mytheme//index';
  const slug = compoundId.includes('//') ? compoundId.split('//')[1] ?? 'index' : compoundId;
  const theme = compoundId.includes('//') ? compoundId.split('//')[0] ?? '' : '';
  const status = (STATUS_MAP['draft'] ?? 'DRAFT') as any;
  const data = { title: compoundId, slug, status, content: '' };
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: data,
    create: { id: explicitId, authorId, ...data, type: 'WP_TEMPLATE' as any, format: 'STANDARD' as any, commentStatus: 'OPEN' as any, pingStatus: 'OPEN' as any },
  });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_wp_template_id' } }, update: { metaValue: compoundId }, create: { postId: post.id, metaKey: '_wp_template_id', metaValue: compoundId } });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_template_theme' } }, update: { metaValue: theme }, create: { postId: post.id, metaKey: '_template_theme', metaValue: theme } });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_template_source' } }, update: { metaValue: 'custom' }, create: { postId: post.id, metaKey: '_template_source', metaValue: 'custom' } });
  await this.prisma.postMeta.upsert({
    where: { postId_metaKey: { postId: post.id, metaKey: '_wp_template_area' } },
    update: { metaValue: param3 ?? 'uncategorized' },
    create: { postId: post.id, metaKey: '_wp_template_area', metaValue: param3 ?? 'uncategorized' },
  });
  this.ids.set(param1, compoundId);
});
