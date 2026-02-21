import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Use regex to avoid ambiguity with specific step definitions like
// '查詢結果的 supports 應包含 {string}' and '查詢結果的 font_face_settings 應包含 {string}'.
// This pattern matches generic nested-object access patterns (attributes, keywords, etc.)
// but not 'supports' or 'font_face_settings' which have dedicated step definitions.
Then(/^查詢結果的 (?!supports|font_face_settings|attributes|keywords)(\S+) 應包含 "([^"]*)"$/, async function (this: CustomWorld, objectKey: string, key: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const result = this.queryResult as Record<string, unknown>;
  const nested = result[objectKey] as Record<string, unknown> | undefined;
  assert.ok(nested, `查詢結果不包含 "${objectKey}" 欄位`);
  assert.ok(
    key in nested,
    `"${objectKey}" 不包含 "${key}" 欄位，實際 keys 為 ${Object.keys(nested).join(', ')}`
  );
});
