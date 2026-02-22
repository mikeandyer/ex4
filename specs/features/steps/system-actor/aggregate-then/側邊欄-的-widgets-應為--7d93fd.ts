import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('側邊欄 {string} 的 widgets 應為 [{string},{string},{string}]', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
    await this.prisma.user.findFirst();
});
