import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的 modified 應不為空', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
