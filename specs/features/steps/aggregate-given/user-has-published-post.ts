import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 有已發布文章', async function (this: CustomWorld, userName: string) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID，請先建立用戶`);

  await this.prisma.post.create({
    data: {
      authorId: userId,
      title: `Published Post by ${userName}`,
      status: 'PUBLISH',
      type: 'POST',
      slug: `published-post-${userName.toLowerCase()}-${Date.now()}`,
      content: '',
      excerpt: '',
      format: 'STANDARD',
      commentStatus: 'OPEN',
      pingStatus: 'OPEN',
    },
  });
});
