import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中無已註冊的區塊模式分類', async function (this: CustomWorld) {
  await this.prisma.user.findFirst();

});
