import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶永久刪除媒體 {string}', async function (this: CustomWorld, mediaId: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;

  const response = await fetch(`${this.baseUrl}/api/media/${dbId}?force=true`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
