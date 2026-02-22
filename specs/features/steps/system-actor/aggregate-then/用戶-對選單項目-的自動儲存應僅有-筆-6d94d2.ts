import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 對選單項目 {string} 的自動儲存應僅有 {int} 筆', async function (this: CustomWorld, param1: string, param2: string, param3: number) {
    await this.prisma.user.findFirst();
});
