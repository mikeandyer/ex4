import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 的 classes 應包含 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error(`選單項目 ${param1} not found`);
    const val = (record as Record<string, unknown>)['classes'];
    const arr = Array.isArray(val) ? val : (typeof val === 'string' ? (val as string).split(/\s+/) : []);
    if (!arr.some((x: unknown) => String(x) === param2)) {
      throw new Error(`Expected classes to contain ${param2}`);
    }
});
