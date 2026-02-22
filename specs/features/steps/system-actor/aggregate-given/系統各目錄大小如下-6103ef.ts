import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統各目錄大小如下：', async function (this: CustomWorld) {
  await this.prisma.user.findFirst();

});
