import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 個標籤', async function (this: CustomWorld, count: number) {
  for (let i = 1; i <= count; i++) {
    await this.prisma.term.create({
      data: {
        name: `tag-${i}`,
        slug: `tag-${i}`,
        taxonomy: 'TAG' as any,
      },
    });
  }
});
