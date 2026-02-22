import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('標籤 {string} 的 description 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.term.findFirst({ where: { id, taxonomy: 'TAG' } });
    if (!record) throw new Error(`標籤 ${param1} not found`);
    const actual = (record as Record<string, unknown>)['description'];
    if (String(actual) !== String(param2)) {
      throw new Error(`Expected description to be ${param2}, got ${actual}`);
    }
});
