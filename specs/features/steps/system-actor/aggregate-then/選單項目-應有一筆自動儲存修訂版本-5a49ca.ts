import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 應有一筆自動儲存修訂版本', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const count = await this.prisma.post.count({ where: { parentId: id, type: 'REVISION' } });
    if (count < 1) throw new Error('Expected at least 1 autosave revision');
});
