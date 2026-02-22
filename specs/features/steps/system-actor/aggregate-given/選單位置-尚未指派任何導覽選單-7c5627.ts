import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('選單位置 {string} 尚未指派任何導覽選單', async function (this: CustomWorld, param1: string) {
  const optKey = 'theme_location_' + param1;
  await this.prisma.option.deleteMany({ where: { optionName: optKey } });

});
