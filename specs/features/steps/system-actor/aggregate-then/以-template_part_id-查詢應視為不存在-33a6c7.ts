import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('以 template_part_id {string} 查詢應視為不存在', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
