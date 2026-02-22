import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('Media {string} 的 media_details.sizes 應包含 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
