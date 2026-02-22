import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('操作失敗', async function (this: CustomWorld) {
  if (this.lastResponse) {
    // API-Actor path: check HTTP response
    const body = await this.lastResponse.clone().text();
    assert.ok(
      this.lastResponse.status >= 400,
      `預期失敗（4XX 或 5XX），實際 ${this.lastResponse.status}: ${body}`,
    );

    // 解析 error body 供後續 error-message 驗證
    if (body) {
      try {
        this.queryResult = JSON.parse(body);
      } catch {
        // 非 JSON body
      }
    }
  } else {
    // System-Actor path: check lastError is set
    assert.ok(
      this.lastError !== null,
      '預期操作失敗，但沒有捕獲到例外',
    );
  }
});
