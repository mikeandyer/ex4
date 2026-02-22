import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的 slug 不為空', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'WP_BLOCK' } });
    if (!record) throw new Error(`區塊 ${param1} not found`);
    const actual = (record as Record<string, unknown>)['slug'];
    if (actual === null || actual === undefined || String(actual).trim() === '') {
      throw new Error(`Expected slug to be non-empty`);
    }
});
