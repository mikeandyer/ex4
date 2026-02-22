import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('目標網址 {string} 無法存取', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
