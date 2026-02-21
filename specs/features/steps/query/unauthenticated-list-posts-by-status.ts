import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'draft', '待審': 'pending', '已發布': 'publish',
  '私密': 'private', '排程': 'future', '回收桶': 'trash',
};

When('未認證用戶查詢文章列表，篩選狀態為 {string}', async function (this: CustomWorld, status: string) {
  const mappedStatus = statusMap[status] ?? status;
  const params = new URLSearchParams({ status: mappedStatus });
  const response = await fetch(`${this.baseUrl}/api/posts?${params}`);

  this.lastResponse = response;
});
