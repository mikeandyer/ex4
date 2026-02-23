import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid, revisionRefToUuid } from '../helpers/post-given-helper';

Given('選單項目 {string} 有 {int} 筆修訂版本，包含 {string}', async function (this: CustomWorld, param1: string, param2: number, param3: string) {
  const parentId = this.ids.get(param1) ?? param1;
  const authorId = (await this.prisma.user.findFirst())?.id;
  if (!authorId) throw new Error('No user exists');
  const count = param2;
  for (let i = 1; i <= count; i++) {
    const revRef = `REV-${String(i).padStart(3, '0')}`;
    const revId = revisionRefToUuid(revRef);
    await this.prisma.post.upsert({
      where: { id: revId },
      update: { parentId, type: 'REVISION' },
      create: {
        id: revId,
        authorId,
        parentId,
        title: `Revision ${i}`,
        slug: `rev-${i}`,
        type: 'REVISION',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
      },
    });
    this.ids.set(revRef, revId);
  }
});
