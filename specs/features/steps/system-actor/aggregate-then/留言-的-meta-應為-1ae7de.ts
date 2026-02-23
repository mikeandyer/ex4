import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('留言 {string} 的 meta {string} 應為 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const id = this.ids.get(param1) ?? param1;
    const meta = await this.prisma.commentMeta.findUnique({
      where: { commentId_metaKey: { commentId: id, metaKey: param2 } },
    });
    const actual = meta?.metaValue ?? '';
    if (actual !== param3) throw new Error(`Expected meta "${param2}" to be "${param3}", got "${actual}"`);
});
