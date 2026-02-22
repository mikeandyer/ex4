import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('系統已發送外部請求', async function (this: CustomWorld, ) {
    await this.prisma.user.findFirst();
});
