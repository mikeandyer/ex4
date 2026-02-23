import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中無已註冊的字型集合', async function (this: CustomWorld) {
  await this.prisma.option.deleteMany({
    where: { optionName: { startsWith: 'font_collection_' } },
  });
});
