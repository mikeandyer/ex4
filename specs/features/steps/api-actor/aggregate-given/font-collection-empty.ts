import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 系統中沒有已註冊的字型集合
 * @description 確保系統中不存在任何字型集合（清除所有已註冊的字型集合資料）
 * @example
 *   Given 系統中沒有已註冊的字型集合
 */
Given('系統中沒有已註冊的字型集合', async function (this: CustomWorld) {
  await this.prisma.option.deleteMany({
    where: { optionName: { startsWith: 'font_collection_' } },
  });
});
