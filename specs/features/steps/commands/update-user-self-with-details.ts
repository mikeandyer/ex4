import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新自己的用戶資料：', async function (this: CustomWorld, actorName: string, table: DataTable) {
  /**
   * TODO: [事件風暴部位: Command - UpdateUser]
   * TODO: 參考 Command-Handler.md 實作
   * TODO: 調用 HTTP PUT /api/users/me（使用 /me 端點，含多個欄位）
   * - const token = this.memo.get(actorName)
   * - const row = table.hashes()[0]
   * - this.lastResponse = await fetch(`${this.baseUrl}/api/users/me`, { method: 'PUT', headers: { Authorization: `Bearer ${token}` }, body: JSON.stringify(row) })
   */
});
