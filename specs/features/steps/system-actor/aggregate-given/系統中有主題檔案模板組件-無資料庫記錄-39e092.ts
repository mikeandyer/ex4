import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有主題檔案模板組件 {string}，無資料庫記錄', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
