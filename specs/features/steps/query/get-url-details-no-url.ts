import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 取得網址詳細資訊，未提供 url', async function (this: CustomWorld, userName: string) {
  /**
   * TODO: [事件風暴部位: Query - GetUrlDetails]
   * TODO: 參考 Query-Handler.md 實作
   * TODO: 調用 HTTP GET /api/url-details（不帶 url 參數）
   * - const token = this.memo.get(userName)
   * - this.lastResponse = await fetch(`${this.baseUrl}/api/url-details`, { headers: { Authorization: `Bearer ${token}` } })
   */
});
