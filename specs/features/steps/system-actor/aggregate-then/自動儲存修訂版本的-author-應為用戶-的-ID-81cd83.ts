import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('自動儲存修訂版本的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, param1: string) {
    const record = await this.prisma.post.findFirst({ where: { type: 'REVISION' }, orderBy: { createdAt: 'desc' } });
    if (!record) throw new Error('No revision found');
    const expectedId = this.ids.get(param1) ?? param1;
    if (record.authorId !== expectedId) {
      throw new Error(`Expected author to be ${param1}, got ${record.authorId}`);
    }
});
