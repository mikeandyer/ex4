import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有主題檔案範本 {string}', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
