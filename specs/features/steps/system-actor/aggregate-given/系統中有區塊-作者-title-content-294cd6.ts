import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

Given('系統中有區塊 {string}，作者 {string}，title {string}，content {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = this.ids.get(param2) ?? (await this.prisma.user.findFirst({ where: { username: param2.toLowerCase() } }))?.id ?? (await this.prisma.user.findFirst())?.id;
  if (!authorId) throw new Error(`No user for author ${param2}`);
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { authorId, title: param3, slug: param3.toLowerCase().replace(/\s+/g, '-'), content: param4 },
    create: { id: explicitId, authorId, title: param3, slug: param3.toLowerCase().replace(/\s+/g, '-'), status: 'PUBLISH', type: 'WP_BLOCK', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', content: param4 },
  });
  this.ids.set(param1, post.id);

});
