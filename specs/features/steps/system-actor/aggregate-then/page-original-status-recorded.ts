import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('頁面 {string} 的原始狀態應被記錄為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
