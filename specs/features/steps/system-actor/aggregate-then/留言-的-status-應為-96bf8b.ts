import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('留言 {string} 的 status 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.comment.findUnique({ where: { id } });
    if (!record) throw new Error(`Comment ${param1} not found`);
    const actual = String((record as Record<string, unknown>)['status'] ?? '').toLowerCase();
    const expected = param2.toLowerCase();
    if (actual !== expected) {
      throw new Error(`Expected status to be ${param2}, got ${(record as Record<string, unknown>)['status']}`);
    }
});
