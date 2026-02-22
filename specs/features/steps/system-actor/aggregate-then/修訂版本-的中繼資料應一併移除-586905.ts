import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('修訂版本 {string} 的中繼資料應一併移除', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
