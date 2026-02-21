/**
 * Page-Setup Handler: 用戶已開啟頁面編輯器
 *
 * 對應 Gherkin:
 *   Given 用戶已開啟頁面 "PAGE-001" 的編輯器
 *
 * 組合步驟：設定 auth token + 導航到編輯器。
 * 用於 drag-block-to-canvas.feature 的前置條件。
 */
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶已開啟頁面 {string} 的編輯器', async function (this: CustomWorld, pageId: string) {
  await this.injectAuthToken();
  await this.page!.goto(`${this.baseUrl}/pages/${pageId}/edit`);
  await this.page!.waitForSelector('[data-testid="editor-canvas"]', { timeout: 30_000 });
});
