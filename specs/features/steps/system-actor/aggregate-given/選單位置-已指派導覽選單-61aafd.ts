import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('選單位置 {string} 已指派導覽選單 {string}', async function (this: CustomWorld, param1: string, param2: string) {
  const menuId = this.ids.get(param2) ?? param2;
  const optKey = 'theme_location_' + param1;
  await this.prisma.option.upsert({
    where: { optionName: optKey },
    update: { optionValue: menuId },
    create: { optionName: optKey, optionValue: menuId },
  });
  this.ids.set(param1, menuId);

});
