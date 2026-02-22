import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('Media {string} 應可被上傳者 {string} 查詢', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
