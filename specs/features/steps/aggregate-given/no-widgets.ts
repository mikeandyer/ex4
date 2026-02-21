import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中無已部署小工具', async function (this: CustomWorld) {
  await this.prisma.widget.deleteMany({});
});
