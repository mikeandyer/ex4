import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 回應的 Content-Disposition 應包含佈景主題名稱 {string}
 * @feature edit-site-export
 * @desc 驗證 Content-Disposition 標頭的 filename 部分包含佈景主題名稱
 */
Then('回應的 Content-Disposition 應包含佈景主題名稱 {string}', async function (this: CustomWorld, themeName: string) {
  assert.ok(this.lastResponse, '沒有可用的 response');

  // TODO: 從 Content-Disposition 標頭中驗證 filename 包含佈景主題名稱
  // 預期格式類似: attachment; filename=twentytwentyfive.zip
  const disposition = this.lastResponse.headers.get('content-disposition');
  assert.ok(disposition, 'Content-Disposition 標頭不存在');
  assert.ok(
    disposition.includes(themeName),
    `Content-Disposition 的 filename 不包含佈景主題名稱 "${themeName}"，實際值 "${disposition}"`,
  );
});
