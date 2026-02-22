import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目的 menu_order 應為 {int}', async function (this: CustomWorld, param1: number) {
    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    const actual = (record as Record<string, unknown>)['menu_order'];
    if (Number(actual) !== param1) {
      throw new Error(`Expected menu_order to be ${param1}, got ${actual}`);
    }
});
