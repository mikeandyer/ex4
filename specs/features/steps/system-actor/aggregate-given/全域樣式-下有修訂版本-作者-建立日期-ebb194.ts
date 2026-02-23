import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid, revisionRefToUuid } from '../helpers/post-given-helper';

Given('全域樣式 {string} 下有修訂版本 {string}，作者 {string}，建立日期 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const parentId = this.ids.get(param1) ?? param1;
  const authorId = (await this.prisma.user.findFirst())?.id;
  if (!authorId) throw new Error('No user exists');
  const revId = revisionRefToUuid(param2 ?? 'rev-1');
  await this.prisma.post.upsert({
    where: { id: revId },
    update: { parentId, type: 'REVISION' },
    create: { id: revId, authorId, parentId, title: 'Revision', slug: 'rev', type: 'REVISION', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(param2, revId);

});
