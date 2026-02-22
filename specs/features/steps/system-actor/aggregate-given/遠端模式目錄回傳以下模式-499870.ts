import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('遠端模式目錄回傳以下模式：', async function (this: CustomWorld) {
  await this.prisma.user.findFirst();

});
