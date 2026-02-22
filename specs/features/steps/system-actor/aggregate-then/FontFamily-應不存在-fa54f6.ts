import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('FontFamily {string} 應不存在', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
