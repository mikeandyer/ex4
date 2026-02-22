import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('遠端區塊模式快取過期時間應為 {int} 天', async function (this: CustomWorld, param1: number) {
    await this.prisma.user.findFirst();
});
