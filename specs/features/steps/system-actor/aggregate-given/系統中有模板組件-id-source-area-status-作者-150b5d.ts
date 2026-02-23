import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有模板組件 {string}，id {string}，source {string}，area {string}，status {string}，作者 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string, param6: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const compoundId = param2;
  const slug = compoundId.includes('//') ? compoundId.split('//')[1] ?? 'part' : compoundId;
  const theme = compoundId.includes('//') ? compoundId.split('//')[0] ?? '' : '';
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: slug, slug, content: '', status: (param5 ?? 'PUBLISH').toUpperCase() as any },
    create: {
      id: explicitId,
      authorId,
      title: slug,
      slug,
      type: 'WP_TEMPLATE_PART' as any,
      format: 'STANDARD' as any,
      commentStatus: 'OPEN' as any,
      pingStatus: 'OPEN' as any,
      content: '',
      status: (param5 ?? 'PUBLISH').toUpperCase() as any,
    },
  });
  const metaEntries = [
    { metaKey: '_wp_template_id', metaValue: compoundId },
    { metaKey: '_template_theme', metaValue: theme },
    { metaKey: '_template_source', metaValue: param3 ?? 'custom' },
    { metaKey: 'area', metaValue: param4 ?? 'uncategorized' },
  ];
  for (const entry of metaEntries) {
    await this.prisma.postMeta.upsert({
      where: { postId_metaKey: { postId: post.id, metaKey: entry.metaKey } },
      update: { metaValue: entry.metaValue },
      create: { postId: post.id, ...entry },
    });
  }
  this.ids.set(param1, post.id);
});
