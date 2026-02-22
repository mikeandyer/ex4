import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 的 parent 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error(`選單項目 ${param1} not found`);
    const actual = (record as Record<string, unknown>)['parent'];
    if (String(actual) !== String(param2)) {
      throw new Error(`Expected parent to be ${param2}, got ${actual}`);
    }
});
