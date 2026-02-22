import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('區塊 {string} 已有 {string} 的自動儲存，title {string}，content {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  await this.prisma.user.findFirst();

});
