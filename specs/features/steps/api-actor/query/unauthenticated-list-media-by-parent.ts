import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢媒體列表，篩選附加文章為 {string}', async function (this: CustomWorld, postId: string) {
  const postDbId = this.ids.get(postId) ?? postId;
  const params = new URLSearchParams({ parent: postDbId });
  const response = await fetch(`${this.baseUrl}/api/media?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
