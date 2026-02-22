import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('遠端區塊模式快取已過期', async function (this: CustomWorld) {
  await this.prisma.user.findFirst();

});
