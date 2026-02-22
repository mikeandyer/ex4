import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('模板組件 {string} 的 content 應為空', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'WP_TEMPLATE_PART' } });
    if (!record) throw new Error(`模板組件 ${param1} not found`);
    const actual = (record as Record<string, unknown>)['content'];
    if (actual !== null && actual !== undefined && String(actual).trim() !== '') {
      throw new Error(`Expected content to be empty, got ${actual}`);
    }
});
