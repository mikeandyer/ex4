import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 回應不包含分頁標頭
 * @feature edit-site-export
 * @desc 驗證 HTTP 回應不包含 X-WP-Total 與 X-WP-TotalPages 分頁標頭
 */
Then('回應不包含分頁標頭', async function (this: CustomWorld) {
  assert.ok(this.lastResponse, '沒有可用的 response');

  // TODO: 驗證回應中不含標準 WP 分頁標頭
  const total = this.lastResponse.headers.get('x-wp-total');
  const totalPages = this.lastResponse.headers.get('x-wp-totalpages');

  assert.strictEqual(total, null, `不應包含 X-WP-Total 標頭，但實際值為 "${total}"`);
  assert.strictEqual(totalPages, null, `不應包含 X-WP-TotalPages 標頭，但實際值為 "${totalPages}"`);
});
