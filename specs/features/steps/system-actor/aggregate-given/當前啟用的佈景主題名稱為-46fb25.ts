import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('當前啟用的佈景主題名稱為 {string}', async function (this: CustomWorld, param1: string) {
  await this.prisma.option.upsert({
    where: { optionName: 'stylesheet' },
    update: { optionValue: param1 },
    create: { optionName: 'stylesheet', optionValue: param1, autoload: true },
  });
  await this.prisma.option.upsert({
    where: { optionName: 'template' },
    update: { optionValue: param1 },
    create: { optionName: 'template', optionValue: param1, autoload: true },
  });
});
