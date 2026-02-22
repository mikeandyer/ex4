import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中沒有任何導覽選單（Navigation）', async function (this: CustomWorld) {
  await this.prisma.user.findFirst();

});
