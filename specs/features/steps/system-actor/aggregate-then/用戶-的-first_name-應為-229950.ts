import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 first_name 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.user.findUnique({ where: { id } });
    if (!record) throw new Error(`User ${param1} not found`);
    const actual = (record as Record<string, unknown>)['firstName'] ?? (record as Record<string, unknown>)['first_name'];
    if (String(actual) !== String(param2)) {
      throw new Error(`Expected first_name to be ${param2}, got ${actual}`);
    }
});
