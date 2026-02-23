import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有佈景主題 {string}，status {string}，name {string}，version {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  await this.prisma.theme.upsert({
    where: { id: param1 },
    update: { name: param3, status: param2, version: param4 },
    create: {
      id: param1,
      name: param3,
      stylesheet: param1,
      template: param1,
      status: param2,
      version: param4,
      isBlockTheme: true,
    },
  });
  this.ids.set(param1, param1);
});
