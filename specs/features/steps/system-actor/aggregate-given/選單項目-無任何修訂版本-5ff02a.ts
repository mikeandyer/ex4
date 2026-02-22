import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('選單項目 {string} 無任何修訂版本', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
