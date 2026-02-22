import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('模板組件 {string} 的 has_theme_file 應為 false', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'WP_TEMPLATE_PART' } });
    if (!record) throw new Error(`模板組件 ${param1} not found`);
    const actual = (record as Record<string, unknown>)['has_theme_file'];
    const expectedId = ['parent', 'author', 'parentId', 'authorId'].includes(field) ? (this.ids.get(String(param2)) ?? param2) : param2;
    if (String(actual) !== String(expectedId)) {
      throw new Error(`Expected has_theme_file to be ${param2}, got ${actual}`);
    }
});
