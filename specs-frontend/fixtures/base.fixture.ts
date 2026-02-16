import { test as base, type Page } from '@playwright/test';
import { createBdd } from 'playwright-bdd';

/**
 * BddWorld — 共享可變狀態，等同於 Behave 的 context。
 *
 * Behave 版：environment.py 的 before_scenario() 把東西放進 context
 * Playwright 版：這個 class 就是 context，每個 Scenario 自動建立一個新的
 *
 * 生命週期：
 *   Scenario 開始 → new BddWorld(page) → 交給 step definitions 使用 → Scenario 結束 → 自動銷毀
 */
export class BddWorld {
  /** 當前已登入的用戶名稱（Given 步驟設定，後續步驟讀取） */
  currentUser = '';

  /** 最近一次建立的資源 ID（用於導航到詳情頁等場景） */
  lastCreatedId = '';

  constructor(public page: Page) {}
}

/**
 * 擴展 Playwright 的 test fixture，加入 BddWorld。
 *
 * 等同於 Behave 的 environment.py：
 *   before_scenario(context) → world fixture setup
 *   after_scenario(context)  → world fixture teardown（Playwright 自動處理）
 */
export const test = base.extend<{ world: BddWorld }>({
  world: async ({ page }, use) => {
    const world = new BddWorld(page);
    await use(world);
    // teardown: Playwright 自動關閉 page，無需額外清理
  },
});

/**
 * 匯出自訂的 Given / When / Then。
 *
 * Step Definition 必須從這裡 import，而非從 @cucumber/cucumber。
 * 這樣每個 step 才能拿到 page 和 world。
 */
export const { Given, When, Then } = createBdd(test);
