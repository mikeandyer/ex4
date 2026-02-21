import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'draft', '待審': 'pending', '已發布': 'publish',
  '私密': 'private', '排程': 'future', '回收桶': 'trash',
};

When('用戶 {string} 查詢頁面列表，篩選狀態為 {string}', async function (this: CustomWorld, userName: string, status: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const mappedStatus = statusMap[status] ?? status;
  const params = new URLSearchParams({ status: mappedStatus });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，篩選狀態為 {string}', async function (this: CustomWorld, status: string) {
  const mappedStatus = statusMap[status] ?? status;
  const params = new URLSearchParams({ status: mappedStatus });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});
