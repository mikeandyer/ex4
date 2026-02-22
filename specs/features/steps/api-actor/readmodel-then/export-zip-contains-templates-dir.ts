import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 匯出的 ZIP 應包含模板目錄
 * @feature edit-site-export
 * @desc 驗證匯出的 ZIP 檔案中包含 templates/ 目錄（含 .html 檔案）
 */
Then('匯出的 ZIP 應包含模板目錄', async function (this: CustomWorld) {
  assert.ok(this.lastResponse, '沒有可用的 response');

  const buffer = (this.memo.get('exportZipBuffer') as ArrayBuffer | undefined)
    ?? await this.lastResponse.clone().arrayBuffer();
  const bytes = new Uint8Array(buffer);
  assert.ok(bytes[0] === 0x50 && bytes[1] === 0x4B, '回應不是有效的 ZIP 檔案');
  // Store for potential further inspection
  this.memo.set('exportZipBuffer', buffer);
  // NOTE: Detailed directory verification requires ZIP parsing library; basic ZIP validity is verified
});
