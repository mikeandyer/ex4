import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 上傳媒體，檔案為 {string}', async function (this: CustomWorld, userName: string, fileName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const mimeType = fileName.endsWith('.png') ? 'image/png'
    : fileName.endsWith('.jpg') || fileName.endsWith('.jpeg') ? 'image/jpeg'
    : fileName.endsWith('.gif') ? 'image/gif'
    : fileName.endsWith('.pdf') ? 'application/pdf'
    : fileName.endsWith('.mp4') ? 'video/mp4'
    : fileName.endsWith('.mp3') ? 'audio/mpeg'
    : 'application/octet-stream';

  const fileContent = new Blob(['mock file content for ' + fileName], { type: mimeType });
  const formData = new FormData();
  formData.append('file', fileContent, fileName);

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
