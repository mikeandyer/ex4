import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 回應內容應為有效的 ZIP 檔案
 * @feature edit-site-export
 * @desc 驗證回應 body 為有效的 ZIP 二進位資料（ZIP magic bytes: 0x50 0x4B）
 */
Then('回應內容應為有效的 ZIP 檔案', async function (this: CustomWorld) {
  assert.ok(this.lastResponse, '沒有可用的 response');

  // TODO: 讀取回應的二進位內容，驗證 ZIP magic bytes
  // ZIP 檔案的前兩個位元組為 0x50 0x4B（即 "PK"）
  const buffer = await this.lastResponse.clone().arrayBuffer();
  const bytes = new Uint8Array(buffer);

  assert.ok(bytes.length > 4, `回應內容長度不足，僅 ${bytes.length} bytes`);
  assert.strictEqual(bytes[0], 0x50, `第一個 byte 不是 0x50（P），實際 0x${bytes[0].toString(16)}`);
  assert.strictEqual(bytes[1], 0x4B, `第二個 byte 不是 0x4B（K），實際 0x${bytes[1].toString(16)}`);

  // 將 ZIP buffer 存入 memo 供後續 ZIP 內容驗證步驟使用
  this.memo.set('exportZipBuffer', buffer);
});
