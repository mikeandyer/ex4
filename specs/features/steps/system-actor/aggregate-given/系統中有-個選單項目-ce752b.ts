import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 個選單項目', async function (this: CustomWorld, param1: number) {
  await this.prisma.user.findFirst();

});
