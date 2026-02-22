/**
 * Navigation Handler: 導航到頁面編輯器
 *
 * 對應 Gherkin:
 *   When 用戶前往頁面 "PAGE-001" 的編輯器
 *
 * 使用延遲導航模式：先設定 auth token（若有），再執行 page.goto()。
 */
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶前往頁面 {string} 的編輯器', async function (this: CustomWorld, pageId: string) {
  await this.injectAuthToken();
  await this.page!.goto(`${this.baseUrl}/pages/${pageId}/edit`);
});
