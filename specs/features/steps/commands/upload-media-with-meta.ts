import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]+)" 上傳媒體，檔案為 "([^"]+)"，meta 為 (.+)$/, async function (this: CustomWorld, userName: string, fileName: string, metaJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const fileContent = new Blob(['mock file content'], { type: 'image/jpeg' });
  const formData = new FormData();
  formData.append('file', fileContent, fileName);
  formData.append('meta', metaJson.trim());

  const response = await fetch(`${this.baseUrl}/api/media`, {
    method: 'POST',
    headers: { 'Authorization': `Bearer ${token}` },
    body: formData,
  });

  this.lastResponse = response;
  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
    if (data.id) {
      this.ids.set(fileName, data.id);
    }
  }
});
