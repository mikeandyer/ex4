/**
 * Action Handler: 拖放區塊到畫布
 *
 * 對應 Gherkin:
 *   When 用戶將 "段落" 區塊拖放到畫布
 *   When 用戶將 "標題" 區塊拖放到畫布
 *   When 用戶將 "圖片" 區塊拖放到畫布
 *
 * 透過 GrapeJS editor API 執行區塊插入（等同使用者拖放的結果）。
 * GrapeJS 的拖放內部會呼叫 editor.addComponents(block.content)，
 * 此處直接透過 API 達成相同效果，避免 headless 環境的拖放模擬問題。
 */
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶將 {string} 區塊拖放到畫布', async function (this: CustomWorld, blockTitle: string) {
  const page = this.page!;

  // 透過 GrapeJS editor API 找到區塊並新增到畫布
  const added = await page.evaluate((title: string) => {
    const editor = (window as unknown as Record<string, unknown>).__gjsEditor as
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      { Blocks: { getAll: () => Array<{ get: (k: string) => string }> }; addComponents: (c: string) => unknown[] } | undefined;

    if (!editor) return false;

    // 根據 label 找到對應的區塊
    const block = editor.Blocks.getAll().find(
      (b: { get: (k: string) => string }) => b.get('label') === title,
    );
    if (!block) return false;

    // 新增區塊到畫布（等同拖放結果）
    editor.addComponents(block.get('content'));
    return true;
  }, blockTitle);

  if (!added) {
    throw new Error(`找不到區塊 "${blockTitle}" 或 GrapeJS editor 未初始化`);
  }
});
