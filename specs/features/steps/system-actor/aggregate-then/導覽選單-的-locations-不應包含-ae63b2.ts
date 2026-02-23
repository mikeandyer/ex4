import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('導覽選單 {string} 的 locations 不應包含 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const term = await this.prisma.term.findFirst({ where: { id, taxonomy: 'NAV_MENU' } });
    if (!term) throw new Error(`導覽選單 ${param1} not found`);
    const meta = await this.prisma.termMeta.findUnique({
      where: { termId_metaKey: { termId: term.id, metaKey: 'menu_locations' } },
    });
    const arr: string[] = meta?.metaValue ? JSON.parse(meta.metaValue) : [];
    if (arr.some((x: unknown) => String(x) === param2)) {
      throw new Error(`Expected locations not to contain ${param2}`);
    }
});
