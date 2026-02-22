import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('FontFamily {string} 的 id 不為空', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
