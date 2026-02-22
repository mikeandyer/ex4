import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('WordPress.org 區塊目錄中沒有符合 {string} 的區塊', async function (this: CustomWorld, term: string) {
  // 刪除所有名稱或標題包含 term 的區塊目錄項目，確保搜尋回傳空結果
  await this.prisma.blockDirectoryItem.deleteMany({
    where: {
      OR: [
        { name: { contains: term } },
        { title: { contains: term } },
        { description: { contains: term } },
        { author: { contains: term } },
      ],
    },
  });
});
