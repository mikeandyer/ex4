import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中無已安裝外掛', async function (this: CustomWorld) {
  await this.prisma.plugin.deleteMany({});
});
