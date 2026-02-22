import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'draft', '待審': 'pending', '已發布': 'publish',
  '私密': 'private', '排程': 'future',
};

When('用戶 {string} 建立頁面，標題為 {string}，狀態為 {string}，date 為 {string}', async function (this: CustomWorld, userName: string, title: string, status: string, date: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const apiStatus = statusMap[status] ?? status;

  const response = await fetch(`${this.baseUrl}/api/pages`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ title, status: apiStatus, date }),
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(title, data.id);
  }
});
