import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有範本 {string}，id {string}，wp_id {int}', async function (this: CustomWorld, param1: string, param2: string, param3: number) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const compoundId = param2;
  const slug = compoundId.includes('//') ? compoundId.split('//')[1] ?? 'index' : compoundId;
  const theme = compoundId.includes('//') ? compoundId.split('//')[0] ?? '' : '';
  const data = { title: slug, slug, status: 'PUBLISH' as const, content: '' };
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: data,
    create: {
      id: explicitId,
      authorId,
      ...data,
      type: 'WP_TEMPLATE' as any,
      format: 'STANDARD' as any,
      commentStatus: 'OPEN' as any,
      pingStatus: 'OPEN' as any,
    },
  });
  const metaEntries = [
    { metaKey: '_wp_template_id', metaValue: compoundId },
    { metaKey: '_template_theme', metaValue: theme },
    { metaKey: '_template_wp_id', metaValue: String(param3) },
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
