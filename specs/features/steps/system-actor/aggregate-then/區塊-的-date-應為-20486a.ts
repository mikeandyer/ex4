import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的 date 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'WP_BLOCK' } });
    if (!record) throw new Error(`區塊 ${param1} not found`);
    const actual = record.publishedAt;
    if (!actual) throw new Error(`區塊 ${param1} has no date`);
    const actualStr = actual.toISOString().replace(/\.\d{3}Z$/, '').replace('Z', '');
    const expectedNorm = param2.replace(/\.\d{3}Z$/, '').replace('Z', '');
    if (!actualStr.startsWith(expectedNorm)) {
      throw new Error(`Expected date to be ${param2}, got ${actualStr}`);
    }
});
