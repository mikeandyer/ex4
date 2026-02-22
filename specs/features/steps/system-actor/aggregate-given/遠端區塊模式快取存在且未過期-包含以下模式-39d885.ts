import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('遠端區塊模式快取存在且未過期，包含以下模式：', async function (this: CustomWorld) {
  await this.prisma.user.findFirst();

});
