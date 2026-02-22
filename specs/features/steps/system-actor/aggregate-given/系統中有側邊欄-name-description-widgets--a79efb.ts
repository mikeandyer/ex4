import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有側邊欄 {string}，name {string}，description {string}，widgets [{string},{string}]', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string) {
  await this.prisma.user.findFirst();

});
