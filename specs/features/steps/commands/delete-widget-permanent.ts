import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 永久刪除小工具 {string}', async function (this: CustomWorld, actorName: string, widgetId: string) {
  /**
   * TODO: [事件風暴部位: Command - DeleteWidget]
   * TODO: 參考 Command-Handler.md 實作
   * TODO: 調用 HTTP DELETE /api/widgets/<id>?force=true（永久刪除）
   * - const token = this.memo.get(actorName)
   * - const id = this.ids.get(widgetId) ?? widgetId
   * - this.lastResponse = await fetch(`${this.baseUrl}/api/widgets/${id}?force=true`, { method: 'DELETE', headers: { Authorization: `Bearer ${token}` } })
   */
});
