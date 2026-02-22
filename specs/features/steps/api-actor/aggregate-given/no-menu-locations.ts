import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中沒有已註冊的選單位置', async function (this: CustomWorld) {
  await this.prisma.option.deleteMany({
    where: { optionName: 'nav_menu_locations' },
  });
});
