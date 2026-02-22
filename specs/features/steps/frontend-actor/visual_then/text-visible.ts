/**
 * Visual-Then Handler: 文字可見性驗證
 *
 * 對應 Gherkin:
 *   Then 頁面應顯示 "頁面不存在"
 */
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '@support/world';

Then('頁面應顯示 {string}', async function (this: CustomWorld, text: string) {
  const page = this.page!;
  await expect(page.getByText(text, { exact: false })).toBeVisible();
});
