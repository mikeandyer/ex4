import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有佈景主題 {string}，status {string}，stylesheet {string}，template {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  await this.prisma.theme.upsert({
    where: { id: param1 },
    update: { stylesheet: param3, template: param4, status: param2 },
    create: {
      id: param1,
      name: param1,
      stylesheet: param3,
      template: param4,
      status: param2,
      isBlockTheme: true,
    },
  });
  this.ids.set(param1, param1);
});
