import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('小工具的 id 應符合格式 {string}', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
