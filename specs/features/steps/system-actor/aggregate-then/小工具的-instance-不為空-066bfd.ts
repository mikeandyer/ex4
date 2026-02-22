import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('小工具的 instance 不為空', async function (this: CustomWorld, ) {
    await this.prisma.user.findFirst();
});
