import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 擁有文章 {string}', async function (this: CustomWorld, param1: string, param2: string) {
  await this.prisma.user.findFirst();

});
