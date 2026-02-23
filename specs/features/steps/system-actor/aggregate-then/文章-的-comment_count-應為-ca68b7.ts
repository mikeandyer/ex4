import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 comment_count 應為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
    const id = this.ids.get(param1) ?? param1;
    const post = await this.prisma.post.findFirst({ where: { id, type: 'POST' } });
    if (!post) throw new Error(`文章 ${param1} not found`);
    const meta = await this.prisma.postMeta.findUnique({
      where: { postId_metaKey: { postId: post.id, metaKey: 'comment_count' } },
    });
    const actualNum = meta?.metaValue != null ? parseInt(meta.metaValue, 10) : NaN;
    if (actualNum !== param2) {
      throw new Error(`Expected comment_count to be ${param2}, got ${actualNum}`);
    }
});
