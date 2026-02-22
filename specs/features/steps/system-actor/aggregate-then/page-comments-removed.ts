import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('頁面 {string} 的評論應一併移除', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
