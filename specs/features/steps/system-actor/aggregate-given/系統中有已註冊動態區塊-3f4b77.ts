import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有已註冊動態區塊 {string}', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
