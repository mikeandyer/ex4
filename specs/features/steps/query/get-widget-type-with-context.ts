import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 取得小工具類型 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, widgetTypeId: string, context: string) {
  /**
   * TODO: [事件風暴部位: Query - GetWidgetType]
   * TODO: 參考 Query-Handler.md 實作
   * TODO: 調用 HTTP GET /api/widget-types/<id>?context=<context>
   * - const token = this.memo.get(userName)
   * - this.lastResponse = await fetch(`${this.baseUrl}/api/widget-types/${widgetTypeId}?context=${context}`, { headers: { Authorization: `Bearer ${token}` } })
   */
});
