import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('外掛 {string} 的 version 不為空', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.plugin.findUnique({ where: { id } });
    if (!record) throw new Error(`外掛 ${param1} not found`);
    const actual = (record as Record<string, unknown>)['version'];
    if (actual === null || actual === undefined || String(actual).trim() === '') {
      throw new Error(`Expected version to be non-empty`);
    }
});
