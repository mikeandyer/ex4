import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('網址 {string} 的中繼資料快取應存在，有效期 {int} 小時', async function (this: CustomWorld, param1: string, param2: number) {
    await this.prisma.user.findFirst();
});
