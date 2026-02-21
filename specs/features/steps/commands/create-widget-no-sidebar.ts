import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立小工具，id_base 為 {string} 但未提供 sidebar', async function (this: CustomWorld, actorName: string, idBase: string) {
  /**
   * TODO: [事件風暴部位: Command - CreateWidget]
   * TODO: 參考 Command-Handler.md 實作
   * TODO: 調用 HTTP POST /api/widgets（不帶 sidebar）
   * - const token = this.memo.get(actorName)
   * - this.lastResponse = await fetch(`${this.baseUrl}/api/widgets`, { method: 'POST', headers: { Authorization: `Bearer ${token}` }, body: JSON.stringify({ id_base: idBase }) })
   */
});
