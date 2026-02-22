import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('外掛 {string} 的 plugin 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.plugin.findUnique({ where: { id } });
    if (!record) throw new Error(`Plugin ${param1} not found`);
    const actual = (record as Record<string, unknown>)['plugin'];
    if (String(actual) !== String(param2)) {
      throw new Error(`Expected plugin to be ${param2}, got ${actual}`);
    }
});
