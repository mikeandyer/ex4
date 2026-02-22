import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有已註冊分類法 {string}，show_in_rest false', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
