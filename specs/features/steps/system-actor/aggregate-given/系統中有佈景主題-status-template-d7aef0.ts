import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有佈景主題 {string}，status {string}，template {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  await this.prisma.theme.upsert({
    where: { id: param1 },
    update: { template: param3, status: param2 },
    create: {
      id: param1,
      name: param1,
      stylesheet: param1,
      template: param3,
      status: param2,
      isBlockTheme: true,
    },
  });
  this.ids.set(param1, param1);
});
