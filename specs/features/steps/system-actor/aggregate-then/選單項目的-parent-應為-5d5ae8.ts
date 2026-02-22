import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目的 parent 應為 {int}', async function (this: CustomWorld, param1: number) {
    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    const actual = (record as Record<string, unknown>)['parent'];
    if (Number(actual) !== param1) {
      throw new Error(`Expected parent to be ${param1}, got ${actual}`);
    }
});
