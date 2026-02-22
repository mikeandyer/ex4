import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('操作成功', async function (this: CustomWorld) {
  if (this.lastResponse) {
    // API-Actor path: check HTTP response status
    const body = await this.lastResponse.clone().text();
    assert.ok(
      [200, 201, 204].includes(this.lastResponse.status),
      `預期成功（2XX），實際 ${this.lastResponse.status}: ${body}`,
    );

    // 若有 body，解析為 JSON 存入 queryResult（供 ReadModel-Then 使用）
    if (body && this.lastResponse.status !== 204) {
      try {
        this.queryResult = JSON.parse(body);
      } catch {
        // 非 JSON body，不解析
      }
    }
  } else {
    // System-Actor path: check lastError from Domain Service call
    assert.strictEqual(
      this.lastError,
      null,
      `預期成功，但拋出例外：${this.lastError?.message}`,
    );
  }
});
