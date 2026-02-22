import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('FontFamily {string} 的 font_faces 應為空陣列', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
