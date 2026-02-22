import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 查詢結果的 font_faces 應包含 {int} 個字型面
 * @description 驗證單一字型家族查詢結果的 font_faces 陣列長度
 * @example
 *   Then 查詢結果的 font_faces 應包含 2 個字型面
 *   Then 查詢結果的 font_faces 應包含 0 個字型面
 */
Then('查詢結果的 font_faces 應包含 {int} 個字型面', function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不應為空');
  const data = this.queryResult as any;
  const fontFaces = Array.isArray(data?.font_faces) ? data.font_faces : [];
  assert.ok(Array.isArray(fontFaces), 'font_faces 應為陣列');
  assert.strictEqual(fontFaces.length, count);
});
