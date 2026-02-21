import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶上傳媒體，檔案為 {string}', async function (this: CustomWorld, fileName: string) {
  const fileContent = new Blob(['mock file content'], { type: 'image/jpeg' });
  const formData = new FormData();
  formData.append('file', fileContent, fileName);

  const response = await fetch(`${this.baseUrl}/api/media`, {
    method: 'POST',
    body: formData,
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
