import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 上傳媒體，檔案大小超過系統限制', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  // Create a file larger than 8MB
  const largContent = new Uint8Array(9 * 1024 * 1024);
  const fileContent = new Blob([largContent], { type: 'image/jpeg' });
  const formData = new FormData();
  formData.append('file', fileContent, 'large-file.jpg');

  const response = await fetch(`${this.baseUrl}/api/media`, {
    method: 'POST',
    headers: { 'Authorization': `Bearer ${token}` },
    body: formData,
  });

  this.lastResponse = response;
});
