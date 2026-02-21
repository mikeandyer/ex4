import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 更新媒體 "([^"]+)"，meta 為 (.+)$/, async function (this: CustomWorld, userName: string, mediaId: string, metaJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(mediaId) ?? mediaId;
  const meta = JSON.parse(metaJson.trim());

  const response = await fetch(`${this.baseUrl}/api/media/${dbId}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify({ meta }),
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
