import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 上傳媒體，檔案為 {string}，author 為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string, fileName: string, authorName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const authorDbId = this.ids.get(authorName);
  if (!authorDbId) throw new Error(`找不到用戶 '${authorName}' 的 ID，請先建立用戶`);

  const fileContent = new Blob(['mock file content'], { type: 'image/jpeg' });
  const formData = new FormData();
  formData.append('file', fileContent, fileName);
  formData.append('author', authorDbId);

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
