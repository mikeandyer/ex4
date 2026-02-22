import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的 meta {string} 應為 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const id = this.ids.get(param1) ?? param1;
    const meta = await this.prisma.postMeta.findUnique({
      where: { postId_metaKey: { postId: id, metaKey: param2 } },
    });
    if (!meta) throw new Error(`區塊 ${param1} meta ${param2} not found`);
    if (meta.metaValue !== param3) {
      throw new Error(`Expected meta ${param2} to be "${param3}", got "${meta.metaValue}"`);
    }
});
