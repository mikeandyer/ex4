import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('字型家族 {string} 下有 {int} 個字型面', async function (this: CustomWorld, param1: string, param2: number) {
  await this.prisma.user.findFirst();

});
