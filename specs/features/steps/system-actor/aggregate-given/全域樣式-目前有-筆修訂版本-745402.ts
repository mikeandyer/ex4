import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('全域樣式 {string} 目前有 {int} 筆修訂版本', async function (this: CustomWorld, param1: string, param2: number) {
  const parentId = this.ids.get(param1) ?? param1;
  const authorId = (await this.prisma.user.findFirst())?.id;
  if (!authorId) throw new Error('No user exists');
  const revId = postRefToUuid(param2 ?? 'rev-1');
  await this.prisma.post.upsert({
    where: { id: revId },
    update: { parentId, type: 'REVISION' },
    create: { id: revId, authorId, parentId, title: 'Revision', slug: 'rev', type: 'REVISION', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(param2, revId);

});
