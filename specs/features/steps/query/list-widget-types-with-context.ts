import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢小工具類型列表，context 為 {string}', async function (this: CustomWorld, userName: string, context: string) {
  /**
   * TODO: [事件風暴部位: Query - ListWidgetTypes]
   * TODO: 參考 Query-Handler.md 實作
   * TODO: 調用 HTTP GET /api/widget-types?context=<context>
   * - const token = this.memo.get(userName)
   * - this.lastResponse = await fetch(`${this.baseUrl}/api/widget-types?context=${context}`, { headers: { Authorization: `Bearer ${token}` } })
   */
});
