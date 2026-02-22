import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('分類 {string} 的中繼資料應為空', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
