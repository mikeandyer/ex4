import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('留言 {string} 的 date 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.comment.findUnique({ where: { id } });
    if (!record) throw new Error(`Comment ${param1} not found`);
    const createdAt = (record as Record<string, unknown>)['createdAt'] ?? (record as Record<string, unknown>)['createdAtGmt'];
    const actual = createdAt instanceof Date ? createdAt.toISOString() : String(createdAt ?? '');
    const expected = param2.replace('Z', '').slice(0, 19);
    const actualNorm = actual.replace('Z', '').slice(0, 19);
    if (actualNorm !== expected) {
      throw new Error(`Expected date to be ${param2}, got ${actual}`);
    }
});
