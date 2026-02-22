import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有佈景主題 {string}，status {string}，stylesheet {string}，template {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  await this.prisma.user.findFirst();

});
