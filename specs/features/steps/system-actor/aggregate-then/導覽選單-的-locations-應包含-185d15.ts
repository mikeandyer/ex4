import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('導覽選單 {string} 的 locations 應包含 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.term.findFirst({ where: { id, taxonomy: 'NAV_MENU' } });
    if (!record) throw new Error(`導覽選單 ${param1} not found`);
    const val = (record as Record<string, unknown>)['locations'];
    const arr = Array.isArray(val) ? val : (typeof val === 'string' ? (val as string).split(/\s+/) : []);
    if (!arr.some((x: unknown) => String(x) === param2)) {
      throw new Error(`Expected locations to contain ${param2}`);
    }
});
