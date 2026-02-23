import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid, STATUS_MAP } from '../helpers/post-given-helper';

Given('系統中有區塊 {string}，status {string}，作者 {string}，password {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = (STATUS_MAP[(param2 ?? 'publish').toLowerCase()] ?? 'PUBLISH') as any;
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: 'Block', slug: 'block', status, content: '', password: param4 ?? null },
    create: { id: explicitId, authorId, title: 'Block', slug: 'block', status, type: 'WP_BLOCK', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', content: '', password: param4 ?? null },
  });
  this.ids.set(param1, post.id);

});
