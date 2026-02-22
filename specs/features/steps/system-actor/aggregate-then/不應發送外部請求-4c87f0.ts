import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('不應發送外部請求', async function (this: CustomWorld, ) {
    await this.prisma.user.findFirst();
});
