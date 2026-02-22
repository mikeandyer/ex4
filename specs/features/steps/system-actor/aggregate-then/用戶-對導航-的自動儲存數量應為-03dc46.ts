import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 對導航 {string} 的自動儲存數量應為 {int}', async function (this: CustomWorld, param1: string, param2: string, param3: number) {
    await this.prisma.user.findFirst();
});
