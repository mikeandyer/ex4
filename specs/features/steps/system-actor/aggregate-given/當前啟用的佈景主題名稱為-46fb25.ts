import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('當前啟用的佈景主題名稱為 {string}', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
