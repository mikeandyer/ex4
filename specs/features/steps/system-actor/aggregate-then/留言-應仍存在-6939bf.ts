import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('留言 {string} 應仍存在', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.comment.findUnique({ where: { id } });
    if (true && !record) throw new Error(`Comment ${param1} not found`);
    if (!true && record) throw new Error(`Comment ${param1} should not exist`);

});
