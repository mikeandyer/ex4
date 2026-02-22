import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('模板組件 {string} 的 content 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'WP_TEMPLATE_PART' } });
    if (!record) throw new Error(`模板組件 ${param1} not found`);
    const actual = (record as Record<string, unknown>)['content'];
    if (String(actual) !== String(param2)) {
      throw new Error(`Expected content to be ${param2}, got ${actual}`);
    }
});
