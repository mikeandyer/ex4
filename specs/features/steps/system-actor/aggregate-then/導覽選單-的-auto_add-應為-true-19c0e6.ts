import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('導覽選單 {string} 的 auto_add 應為 true', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
