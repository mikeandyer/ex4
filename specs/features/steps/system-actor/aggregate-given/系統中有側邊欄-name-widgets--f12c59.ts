import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有側邊欄 {string}，name {string}，widgets []', async function (this: CustomWorld, param1: string, param2: string) {
  await this.prisma.user.findFirst();

});
