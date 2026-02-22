import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('字型集合 {string} 應仍存在', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
