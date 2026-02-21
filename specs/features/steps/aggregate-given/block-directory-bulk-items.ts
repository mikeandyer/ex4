import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('WordPress.org 區塊目錄中有 {int} 筆符合 {string} 的區塊', async function (this: CustomWorld, count: number, term: string) {
  for (let i = 0; i < count; i++) {
    await this.prisma.blockDirectoryItem.create({
      data: {
        id: `${term}-plugin-${i + 1}`,
        name: `developer/${term}-${i + 1}`,
        title: `${term} Plugin ${i + 1}`,
        description: `A ${term} block plugin #${i + 1}`,
        rating: 80,
        ratingCount: 10,
        activeInstalls: 100,
        author: 'BulkAuthor',
        authorBlockRating: 80,
        authorBlockCount: 1,
      },
    });
  }
});
