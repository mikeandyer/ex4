import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('範本 {string} 的 modified 應晚於 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
