import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('佈景主題未註冊任何選單位置', async function (this: CustomWorld) {
  await this.prisma.option.deleteMany({
    where: { optionName: { in: ['nav_menu_locations', '_test_menu_locations_meta'] } },
  });
});
