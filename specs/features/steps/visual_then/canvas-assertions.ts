/**
 * Visual-Then Handler: 畫布相關驗證
 *
 * 對應 Gherkin:
 *   Then 頁面應顯示「畫布」
 *   Then 畫布應為空白
 *   Then 畫布中應包含 N 個區塊
 *   Then 畫布中第 N 個區塊的類型應為 "..."
 *
 * GrapeJS 畫布結構：
 *   .gjs-cv-canvas → 畫布容器
 *     iframe.gjs-frame → 內容 iframe
 *       [data-gjs-type="wrapper"] → GrapeJS wrapper（永遠存在）
 *         > * → 使用者新增的區塊元素
 */
import { Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import type { Page } from 'playwright';
import { CustomWorld } from '@support/world';

/** GrapeJS iframe 中 wrapper 的子元素（= 畫布上的區塊） */
function canvasBlocks(page: Page) {
  return page
    .frameLocator('.gjs-frame')
    .locator('[data-gjs-type="wrapper"] > *');
}

Then('頁面應顯示「畫布」', async function (this: CustomWorld) {
  await expect(this.page!.locator('.gjs-cv-canvas')).toBeVisible();
});

Then('畫布應為空白', async function (this: CustomWorld) {
  await expect(canvasBlocks(this.page!)).toHaveCount(0);
});

Then('畫布中應包含 {int} 個區塊', async function (this: CustomWorld, count: number) {
  await expect(canvasBlocks(this.page!)).toHaveCount(count);
});

Then('畫布中第 {int} 個區塊的類型應為 {string}', async function (this: CustomWorld, nth: number, blockType: string) {
  await expect(canvasBlocks(this.page!).nth(nth - 1)).toHaveAttribute('data-block-type', blockType);
});
