import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已註冊字型集合 {string}，name {string}，description {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  await this.prisma.user.findFirst();

});
