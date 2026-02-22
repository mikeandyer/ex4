import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('模板組件 {string} 的修訂版本數量應為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
    const id = this.ids.get(param1) ?? param1;
    const count = await this.prisma.post.count({ where: { parentId: id, type: 'REVISION' } });
    if (count !== param2) {
      throw new Error(`Expected ${param2} revisions, got ${count}`);
    }
});
