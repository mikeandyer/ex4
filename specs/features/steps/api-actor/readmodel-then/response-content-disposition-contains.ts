import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 回應的 Content-Disposition 應包含 {string}
 * @feature edit-site-export
 * @desc 驗證 HTTP 回應的 Content-Disposition 標頭包含指定字串
 */
Then('回應的 Content-Disposition 應包含 {string}', async function (this: CustomWorld, expected: string) {
  assert.ok(this.lastResponse, '沒有可用的 response');

  // TODO: 從 response headers 取得 Content-Disposition 並驗證包含指定值
  const disposition = this.lastResponse.headers.get('content-disposition');
  assert.ok(disposition, 'Content-Disposition 標頭不存在');
  assert.ok(
    disposition.includes(expected),
    `Content-Disposition 不包含 "${expected}"，實際值 "${disposition}"`,
  );
});
