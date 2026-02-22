import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { commentRefToUuid } from '../helpers/post-given-helper';

Given('系統中有留言 {string}，post {string}，content {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const postId = this.ids.get(param2) ?? param2;
  const explicitId = commentRefToUuid(param1);
  const comment = await this.prisma.comment.upsert({
    where: { id: explicitId },
    update: { postId, content: param3 ?? 'Comment content' },
    create: { id: explicitId, postId, status: 'HOLD', content: param3 ?? 'Comment content' },
  });
  this.ids.set(param1, comment.id);
});
