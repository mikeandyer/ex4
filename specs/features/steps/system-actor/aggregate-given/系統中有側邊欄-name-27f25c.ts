import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有側邊欄 {string}，name {string}', async function (this: CustomWorld, sidebarId: string, name: string) {
  await this.prisma.sidebar.upsert({
    where: { id: sidebarId },
    update: { name },
    create: { id: sidebarId, name },
  });
  this.ids.set(sidebarId, sidebarId);
});
