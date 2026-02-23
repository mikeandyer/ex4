import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid, STATUS_MAP } from '../helpers/post-given-helper';

Given('系統中有區塊 {string}，作者 {string}，status {string}，title {string}，content {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = (STATUS_MAP[(param3 ?? 'publish').toLowerCase()] ?? 'PUBLISH') as any;
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param4 ?? 'Block', slug: (param4 ?? 'block').toLowerCase().replace(/\s+/g, '-'), status, content: param5 ?? '' },
    create: { id: explicitId, authorId, title: param4 ?? 'Block', slug: (param4 ?? 'block').toLowerCase().replace(/\s+/g, '-'), status, type: 'WP_BLOCK', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', content: param5 ?? '' },
  });
  this.ids.set(param1, post.id);

});
