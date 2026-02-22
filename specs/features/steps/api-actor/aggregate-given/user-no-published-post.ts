import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 無已發布文章', async function (this: CustomWorld, userName: string) {
  const userId = this.ids.get(userName);
  if (!userId) return; // user has no posts by default

  await this.prisma.post.deleteMany({
    where: { authorId: userId, status: 'PUBLISH' },
  });
});
