/**
 * State-Then Handler: 導向登入頁面驗證
 *
 * 對應 Gherkin:
 *   Then 頁面應導向登入頁面
 */
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '@support/world';

Then('頁面應導向登入頁面', async function (this: CustomWorld) {
  const page = this.page!;
  await expect(page).toHaveURL(/\/login/);
});
