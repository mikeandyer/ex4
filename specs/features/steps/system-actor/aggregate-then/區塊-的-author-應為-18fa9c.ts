import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的 author 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'WP_BLOCK' }, include: { author: true } });
    if (!record) throw new Error(`區塊 ${param1} not found`);
    const expectedId = this.ids.get(param2) ?? param2;
    const actualId = record.authorId;
    const authorUsername = record.author?.username ?? '';
    if (actualId !== expectedId && authorUsername !== param2) {
      throw new Error(`Expected author to be ${param2}, got ${authorUsername || actualId}`);
    }
});
