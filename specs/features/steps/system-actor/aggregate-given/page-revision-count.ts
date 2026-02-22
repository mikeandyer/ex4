import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('頁面 {string} 的修訂版本數量為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
  await this.prisma.user.findFirst();

});
