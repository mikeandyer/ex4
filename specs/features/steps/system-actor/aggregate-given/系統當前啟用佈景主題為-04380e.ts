import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統當前啟用佈景主題為 {string}', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
