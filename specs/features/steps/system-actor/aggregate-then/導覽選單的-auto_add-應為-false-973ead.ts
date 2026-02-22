import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('導覽選單的 auto_add 應為 false', async function (this: CustomWorld, ) {
    const record = await this.prisma.term.findFirst({ where: { taxonomy: 'NAV_MENU' } });
    if (!record) throw new Error('No nav menu found');
    const meta = await this.prisma.termMeta.findFirst({ where: { termId: record.id, metaKey: 'auto_add' } });
    const actual = meta?.metaValue ?? 'false';
    const expected = 'false';
    if (String(actual) !== expected) {
      throw new Error(`Expected auto_add to be ${expected}, got ${actual}`);
    }
});
