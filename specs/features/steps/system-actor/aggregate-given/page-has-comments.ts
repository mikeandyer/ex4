import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('頁面 {string} 有 {int} 筆評論', async function (this: CustomWorld, param1: string, param2: number) {
  await this.prisma.user.findFirst();

});
