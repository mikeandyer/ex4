/**
 * Visual-Then Handler: 區塊面板可見性驗證
 *
 * 對應 Gherkin:
 *   Then 頁面應顯示「區塊面板」
 *   Then 區塊面板應包含分類 "text"
 *   Then "text" 分類下應包含區塊 "段落"
 *
 * GrapeJS 區塊面板 DOM 結構：
 *   #block-panel
 *     .gjs-block-category
 *       .gjs-title  → 分類名稱
 *       .gjs-blocks-c
 *         .gjs-block → 區塊項目（含 label 文字）
 */
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '@support/world';

Then('頁面應顯示「區塊面板」', async function (this: CustomWorld) {
  const page = this.page!;
  await expect(page.locator('[data-testid="block-panel"]')).toBeVisible();
});

Then('區塊面板應包含分類 {string}', async function (this: CustomWorld, category: string) {
  const page = this.page!;
  // GrapeJS 將分類名稱渲染在 .gjs-title 元素中
  const categoryTitle = page
    .locator('[data-testid="block-panel"] .gjs-block-category')
    .filter({ has: page.locator(`.gjs-title:has-text("${category}")`) });
  await expect(categoryTitle.first()).toBeVisible();
});

Then('{string} 分類下應包含區塊 {string}', async function (this: CustomWorld, category: string, blockTitle: string) {
  const page = this.page!;
  // 找到對應分類的區塊容器
  const categorySection = page
    .locator('[data-testid="block-panel"] .gjs-block-category')
    .filter({ has: page.locator(`.gjs-title:has-text("${category}")`) });
  await expect(categorySection.getByText(blockTitle)).toBeVisible();
});
