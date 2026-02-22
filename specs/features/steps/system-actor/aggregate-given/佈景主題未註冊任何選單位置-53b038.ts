import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('佈景主題未註冊任何選單位置', async function (this: CustomWorld) {
  await this.prisma.user.findFirst();

});
