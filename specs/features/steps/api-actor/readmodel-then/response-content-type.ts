import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 回應的 Content-Type 應為 {string}
 * @feature edit-site-export
 * @desc 驗證 HTTP 回應的 Content-Type 標頭值
 */
Then('回應的 Content-Type 應為 {string}', async function (this: CustomWorld, expectedType: string) {
  assert.ok(this.lastResponse, '沒有可用的 response');

  // TODO: 從 response headers 取得 Content-Type 並比對
  const contentType = this.lastResponse.headers.get('content-type');
  assert.ok(contentType, 'Content-Type 標頭不存在');
  assert.ok(
    contentType.includes(expectedType),
    `Content-Type 不符：預期包含 "${expectedType}"，實際 "${contentType}"`,
  );
});
