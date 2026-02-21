import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 個已發布區塊', async function (this: CustomWorld, count: number) {
  // 取第一個可用的用戶 ID 作為 authorId
  const authorId = this.ids.values().next().value;
  if (!authorId) throw new Error('找不到可用的用戶 ID，請先建立用戶');

  const baseDate = new Date('2026-01-01T00:00:00Z');

  for (let i = 0; i < count; i++) {
    const date = new Date(baseDate.getTime() + i * 86400000); // 每筆間隔一天
    await this.prisma.post.create({
      data: {
        authorId,
        title: `Published Block ${i + 1}`,
        slug: `published-block-${i + 1}`,
        content: null,
        status: 'PUBLISH' as any,
        type: 'WP_BLOCK' as any,
        publishedAt: date,
        createdAt: date,
        updatedAt: date,
      },
    });
  }
});
