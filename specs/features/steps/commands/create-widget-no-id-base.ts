import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立小工具但未提供 id_base，sidebar 為 {string}', async function (this: CustomWorld, actorName: string, sidebar: string) {
  /**
   * TODO: [事件風暴部位: Command - CreateWidget]
   * TODO: 參考 Command-Handler.md 實作
   * TODO: 調用 HTTP POST /api/widgets（不帶 id_base）
   * - const token = this.memo.get(actorName)
   * - this.lastResponse = await fetch(`${this.baseUrl}/api/widgets`, { method: 'POST', headers: { Authorization: `Bearer ${token}` }, body: JSON.stringify({ sidebar }) })
   */
});
