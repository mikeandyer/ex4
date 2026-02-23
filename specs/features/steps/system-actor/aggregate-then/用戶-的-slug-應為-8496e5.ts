import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 slug 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    let id = this.ids.get(param1);
    if (!id) {
      const u = await this.prisma.user.findFirst({ where: { username: param1 } });
      id = u?.id ?? param1;
    }
    const record = await this.prisma.user.findUnique({ where: { id } });
    if (!record) throw new Error(`User ${param1} not found`);
    const actual = (record as Record<string, unknown>)['slug'];
    if (String(actual) !== String(param2)) {
      throw new Error(`Expected slug to be ${param2}, got ${actual}`);
    }
});
