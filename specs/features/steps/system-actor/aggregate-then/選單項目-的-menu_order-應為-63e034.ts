import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 的 menu_order 應為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error(`選單項目 ${param1} not found`);
    const actual = (record as Record<string, unknown>)['menu_order'];
    const numVal = typeof actual === 'object' && actual && 'id' in actual ? (actual as { id: string }).id : actual;
    const actualNum = typeof numVal === 'string' ? parseInt(numVal, 10) : Number(numVal);
    if (actualNum !== param2) {
      throw new Error(`Expected menu_order to be ${param2}, got ${actualNum}`);
    }
});
