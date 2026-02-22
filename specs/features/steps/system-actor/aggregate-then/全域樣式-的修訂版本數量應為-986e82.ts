import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('全域樣式 {string} 的修訂版本數量應為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
    await this.prisma.user.findFirst();
});
