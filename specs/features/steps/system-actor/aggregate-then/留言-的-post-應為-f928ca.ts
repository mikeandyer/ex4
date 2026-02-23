import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('留言 {string} 的 post 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.comment.findUnique({ where: { id } });
    if (!record) throw new Error(`Comment ${param1} not found`);
    const actual = (record as Record<string, unknown>)['postId'] ?? (record as Record<string, unknown>)['post'];
    const expected = this.ids.get(param2) ?? param2;
    if (String(actual) !== String(expected)) {
      throw new Error(`Expected post to be ${param2}, got ${actual}`);
    }
});
