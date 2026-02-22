import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有主題檔案模板組件 {string}，area {string}', async function (this: CustomWorld, param1: string, param2: string) {
  await this.prisma.user.findFirst();

});
