import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 comment_count 應為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'POST' } });
    if (!record) throw new Error(`文章 ${param1} not found`);
    const actual = (record as Record<string, unknown>)['comment_count'];
    const numVal = typeof actual === 'object' && actual && 'id' in actual ? (actual as { id: string }).id : actual;
    const actualNum = typeof numVal === 'string' ? parseInt(numVal, 10) : Number(numVal);
    if (actualNum !== param2) {
      throw new Error(`Expected comment_count to be ${param2}, got ${actualNum}`);
    }
});
