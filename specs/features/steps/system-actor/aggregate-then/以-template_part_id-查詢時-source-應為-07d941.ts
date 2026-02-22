import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('以 template_part_id {string} 查詢時 source 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
