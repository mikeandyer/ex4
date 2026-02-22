import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('留言 {string} 的 author_email 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.comment.findUnique({ where: { id } });
    if (!record) throw new Error(`Comment ${param1} not found`);
    const actual = (record as Record<string, unknown>)['author_email'];
    const expectedId = ['postId', 'parentId', 'authorId'].includes(field) ? (this.ids.get(param2) ?? param2) : param2;
    if (String(actual) !== String(expectedId)) {
      throw new Error(`Expected author_email to be ${param2}, got ${actual}`);
    }
});
