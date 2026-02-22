import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 筆媒體', async function (this: CustomWorld, param1: number) {
  await this.prisma.user.findFirst();

});
