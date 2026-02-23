import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, STATUS_MAP } from '../helpers/post-given-helper';

Given('系統中有區塊 {string}，作者 {string}，status {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = this.ids.get(param2) ?? (await this.prisma.user.findFirst({ where: { username: param2.toLowerCase() } }))?.id ?? (await this.prisma.user.findFirst())?.id;
  if (!authorId) throw new Error(`No user for author ${param2}`);
  const status = (STATUS_MAP[(param3 ?? 'publish').toLowerCase()] ?? 'PUBLISH') as 'PUBLISH' | 'DRAFT';
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { authorId, title: 'Block', slug: 'block', status, content: '' },
    create: { id: explicitId, authorId, title: 'Block', slug: 'block', status: status as 'PUBLISH' | 'DRAFT', type: 'WP_BLOCK', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', content: '' },
  });
  this.ids.set(param1, post.id);

});
