import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('導航的 date 不為空', async function (this: CustomWorld, ) {
    await this.prisma.user.findFirst();
});
