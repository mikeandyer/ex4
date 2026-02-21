import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新小工具 {string}，sidebar 為 {string}', async function (this: CustomWorld, actorName: string, widgetId: string, sidebar: string) {
  /**
   * TODO: [事件風暴部位: Command - UpdateWidget]
   * TODO: 參考 Command-Handler.md 實作
   * TODO: 調用 HTTP PUT /api/widgets/<id>（更新 sidebar）
   * - const token = this.memo.get(actorName)
   * - const id = this.ids.get(widgetId) ?? widgetId
   * - this.lastResponse = await fetch(`${this.baseUrl}/api/widgets/${id}`, { method: 'PUT', headers: { Authorization: `Bearer ${token}` }, body: JSON.stringify({ sidebar }) })
   */
});
