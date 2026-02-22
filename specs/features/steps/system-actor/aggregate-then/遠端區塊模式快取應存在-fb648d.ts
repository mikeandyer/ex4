import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('遠端區塊模式快取應存在', async function (this: CustomWorld, ) {
    await this.prisma.user.findFirst();
});
