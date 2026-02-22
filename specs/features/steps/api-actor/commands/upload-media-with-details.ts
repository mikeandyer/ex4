import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 上傳媒體：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const row = table.hashes()[0] ?? {};
  const fileName = row['file'] ?? 'test.jpg';
  const mimeType = fileName.endsWith('.png') ? 'image/png' : 'image/jpeg';

  const fileContent = new Blob(['mock file content'], { type: mimeType });
  const formData = new FormData();
  formData.append('file', fileContent, fileName);

  if (row['title']) formData.append('title', row['title']);
  if (row['alt_text']) formData.append('alt_text', row['alt_text']);
  if (row['caption']) formData.append('caption', row['caption']);
  if (row['description']) formData.append('description', row['description']);
  if (row['post']) {
    const postDbId = this.ids.get(row['post']) ?? row['post'];
    formData.append('post', postDbId);
  }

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
