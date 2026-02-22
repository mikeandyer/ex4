import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('頁面修訂版本的 content 應為 {string}', async function (this: CustomWorld, param1: string) {
    const record = await this.prisma.post.findFirst({ where: { type: 'REVISION' }, orderBy: { createdAt: 'desc' } });
    if (!record) throw new Error('No revision found');
    const actual = (record as Record<string, unknown>)['content'];
    const expectedId = field === 'parent' || field === 'author' ? (this.ids.get(param1) ?? param1) : param1;
    if (String(actual) !== String(expectedId)) {
      throw new Error(`Expected content to be ${param1}, got ${actual}`);
    }
});
