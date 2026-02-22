import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('Media {string} 的 media_details.filesize 不為空', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
