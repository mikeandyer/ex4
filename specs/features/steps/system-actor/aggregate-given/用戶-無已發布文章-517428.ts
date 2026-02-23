import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 無已發布文章', async function (this: CustomWorld, param1: string) {
  const userId = this.ids.get(param1) ?? param1;
  await this.prisma.post.deleteMany({
    where: { authorId: userId, type: 'POST', status: 'PUBLISH' },
  });
});
