import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('留言 {string} 的 author_name 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.comment.findUnique({ where: { id } });
    if (!record) throw new Error(`Comment ${param1} not found`);
    const actual = String((record as Record<string, unknown>)['authorName'] ?? (record as Record<string, unknown>)['author_name'] ?? '');
    if (actual !== param2) {
      throw new Error(`Expected author_name to be ${param2}, got ${actual}`);
    }
});
