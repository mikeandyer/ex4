import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('小工具的 instance content 應為 {string}', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
