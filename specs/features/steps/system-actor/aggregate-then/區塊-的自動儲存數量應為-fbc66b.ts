import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} {string} 的自動儲存數量應為 {int}', async function (this: CustomWorld, param1: string, param2: string, param3: number) {
    await this.prisma.user.findFirst();
});
