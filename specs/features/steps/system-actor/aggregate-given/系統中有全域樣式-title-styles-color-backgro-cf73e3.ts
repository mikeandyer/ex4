import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有全域樣式 {string}，title {string}，styles color background {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  await this.prisma.user.findFirst();

});
