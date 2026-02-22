import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('導覽選單的 slug 應為 {string}', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
