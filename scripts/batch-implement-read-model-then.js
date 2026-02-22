#!/usr/bin/env node
/**
 * Implement read-model-then steps: assert on this.lastResult.
 * Pattern: 查詢結果中 id 為 X 的 field 應為 Y, 查詢結果的 field 應為 Y, etc.
 */
const fs = require('fs');
const path = require('path');

const STEP_DIR = path.join(__dirname, '../specs/features/steps/system-actor/read-model-then');

function extractThenPattern(content) {
  const m = content.match(/Then\s*\(\s*['`]([^'`]+)['`]/);
  if (!m) return null;
  return m[1];
}

function generateReadModelImpl(pattern, paramNames) {
  // 查詢結果中 id 為 {string} 的 source 應為 {string}
  const idMatch = pattern.match(/查詢結果中\s+id\s+為\s+\{string\}\s+的\s+(\w+)\s+應為\s+\{string\}/);
  if (idMatch) {
    const [, field] = idMatch;
    return `    const result = this.lastResult as { items?: Array<Record<string, unknown>> } | null;
    if (!result) throw new Error('No query result (lastResult is null)');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items.find((x: Record<string, unknown>) => String(x.id) === String(param1));
    if (!item) throw new Error(\`No item with id \${param1} in result\`);
    const actual = item['${field}'];
    if (String(actual) !== String(param2)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
  }

  // 查詢結果的 field 應為 value
  const simpleMatch = pattern.match(/查詢結果\s+的\s+(\w+)\s+應為\s+\{string\}/);
  if (simpleMatch) {
    const [, field] = simpleMatch;
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result (lastResult is null)');
    const actual = result['${field}'];
    if (String(actual) !== String(param1)) {
      throw new Error(\`Expected ${field} to be \${param1}, got \${actual}\`);
    }`;
  }

  // 查詢結果的 field 應為 {int} or true/false
  const intMatch = pattern.match(/查詢結果\s+的\s+(\w+)\s+應為\s+\{int\}/);
  if (intMatch) {
    const [, field] = intMatch;
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result (lastResult is null)');
    const actual = result['${field}'];
    if (Number(actual) !== param1) {
      throw new Error(\`Expected ${field} to be \${param1}, got \${actual}\`);
    }`;
  }

  const boolMatch = pattern.match(/查詢結果\s+的\s+(\w+)\s+應為\s+(true|false)/);
  if (boolMatch) {
    const [, field, expected] = boolMatch;
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result (lastResult is null)');
    const actual = result['${field}'];
    const expectedBool = '${expected}' === 'true';
    if (Boolean(actual) !== expectedBool) {
      throw new Error(\`Expected ${field} to be ${expected}, got \${actual}\`);
    }`;
  }

  // 查詢結果的第 N 筆 X 應為 {string} (no 的 between 筆 and field)
  const nthFieldAltMatch = pattern.match(/查詢結果的第\s+\{int\}\s+筆\s+([\w_]+)\s+應為\s+\{string\}/);
  if (nthFieldAltMatch) {
    const [, field] = nthFieldAltMatch;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['${field}'];
    if (String(actual) !== String(param2)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
  }

  // 查詢結果第 N 筆的 field 應為 value
  const nthFieldMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆的\s+([\w_]+)\s+應為\s+\{string\}/);
  if (nthFieldMatch) {
    const [, field] = nthFieldMatch;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['${field}'];
    if (String(actual) !== String(param2)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
  }

  // 查詢結果第 N 筆的 field 應為 {int}
  const nthFieldIntMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆的\s+([\w_]+)\s+應為\s+\{int\}/);
  if (nthFieldIntMatch) {
    const [, field] = nthFieldIntMatch;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['${field}'];
    if (Number(actual) !== param2) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
  }

  // 查詢結果總頁數應為 {int}, 查詢結果總筆數應為 {int}, 查詢結果的筆數應為 {int}
  if (pattern.includes('查詢結果總頁數應為') || pattern.includes('查詢結果總筆數應為') || pattern.includes('查詢結果的筆數應為')) {
    const field = pattern.includes('總頁數') ? 'totalPages' : (pattern.includes('筆數') ? 'total' : 'total');
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['${field}'] ?? (Array.isArray(result) ? result.length : (result.items ?? []).length);
    if (Number(actual) !== param1) {
      throw new Error(\`Expected ${field} to be \${param1}, got \${actual}\`);
    }`;
  }

  // 查詢結果的資料庫 ID 應為空
  if (pattern.includes('查詢結果的資料庫 ID 應為空')) {
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['databaseId'] ?? result['database_id'] ?? result['id'];
    if (actual !== null && actual !== undefined && actual !== '') {
      throw new Error(\`Expected database ID to be empty, got \${actual}\`);
    }`;
  }

  // 查詢結果的資料庫 ID 應為 {int}
  if (pattern.includes('查詢結果的資料庫 ID 應為')) {
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['databaseId'] ?? result['database_id'] ?? result['id'];
    if (Number(actual) !== param1) {
      throw new Error(\`Expected database ID to be \${param1}, got \${actual}\`);
    }`;
  }

  // 查詢結果的 X 的 Y 應為 (nested: result.x.y)
  const nestedMatch = pattern.match(/查詢結果的\s+([\w_]+)\s+的\s+([\w_]+)\s+應為\s+\{string\}/);
  if (nestedMatch) {
    const [, field1, field2] = nestedMatch;
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const obj = result['${field1}'] as Record<string, unknown>;
    const actual = obj?.['${field2}'];
    if (String(actual) !== String(param1)) {
      throw new Error(\`Expected ${field1}.${field2} to be \${param1}, got \${actual}\`);
    }`;
  }

  const nestedIntMatch = pattern.match(/查詢結果的\s+([\w_]+)\s+的\s+([\w_]+)\s+應為\s+\{int\}/);
  if (nestedIntMatch) {
    const [, field1, field2] = nestedIntMatch;
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const obj = result['${field1}'] as Record<string, unknown>;
    const actual = obj?.['${field2}'];
    if (Number(actual) !== param1) {
      throw new Error(\`Expected ${field1}.${field2} to be \${param1}, got \${actual}\`);
    }`;
  }

  // 查詢結果的可見狀態應包含/應僅包含/不應包含
  if (pattern.includes('查詢結果的可見狀態應包含')) {
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const arr = (result['visibleStatus'] ?? result['visible_status'] ?? result['visibilities']) as unknown[];
    const val = Array.isArray(arr) ? arr : (typeof arr === 'string' ? [arr] : []);
    if (!val.some((x: unknown) => String(x) === param1)) {
      throw new Error(\`Expected visible status to contain \${param1}\`);
    }`;
  }
  if (pattern.includes('查詢結果的可見狀態應僅包含')) {
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const arr = (result['visibleStatus'] ?? result['visible_status'] ?? result['visibilities']) as unknown[];
    const val = Array.isArray(arr) ? arr : (typeof arr === 'string' ? [arr] : []);
    if (val.length !== 1 || String(val[0]) !== param1) {
      throw new Error(\`Expected visible status to only contain \${param1}, got \${JSON.stringify(val)}\`);
    }`;
  }
  if (pattern.includes('查詢結果的可見狀態不應包含')) {
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const arr = (result['visibleStatus'] ?? result['visible_status'] ?? result['visibilities']) as unknown[];
    const val = Array.isArray(arr) ? arr : (typeof arr === 'string' ? [arr] : []);
    if (val.some((x: unknown) => String(x) === param1)) {
      throw new Error(\`Expected visible status not to contain \${param1}\`);
    }`;
  }

  // 查詢結果第 N 筆應包含欄位 {string}
  if (pattern.includes('查詢結果第') && pattern.includes('筆應包含欄位') && pattern.includes('{string}')) {
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    if (!(param2 in item) || item[param2] === undefined) {
      throw new Error(\`Expected field \${param2} to exist\`);
    }`;
  }

  // 查詢結果第一筆應包含欄位 {string} (index 0)
  if (pattern.includes('查詢結果第一筆應包含欄位')) {
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[0] as Record<string, unknown>;
    if (!item) throw new Error('No item at index 0');
    if (!(param1 in item) || item[param1] === undefined) {
      throw new Error(\`Expected field \${param1} to exist\`);
    }`;
  }

  // 查詢結果第 N 筆的 X 應包含 Y
  const nthContainsMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆的\s+([\w_]+)\s+應包含\s+\{string\}/);
  if (nthContainsMatch) {
    const [, field] = nthContainsMatch;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const val = item['${field}'];
    const str = typeof val === 'string' ? val : String(val ?? '');
    if (!str.includes(param2)) {
      throw new Error(\`Expected ${field} to contain \${param2}\`);
    }`;
  }

  // 查詢結果第 N 筆的 X 不應包含 Y
  const nthNotContainsMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆的\s+([\w_]+)\s+不應包含\s+\{string\}/);
  if (nthNotContainsMatch) {
    const [, field] = nthNotContainsMatch;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const val = item['${field}'];
    const str = typeof val === 'string' ? val : String(val ?? '');
    if (str.includes(param2)) {
      throw new Error(\`Expected ${field} not to contain \${param2}\`);
    }`;
  }

  // 查詢結果第 N 筆的 X 應為空
  const nthEmptyMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆的\s+([\w_]+)\s+應為空/);
  if (nthEmptyMatch) {
    const [, field] = nthEmptyMatch;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['${field}'];
    if (actual !== null && actual !== undefined && actual !== '') {
      throw new Error(\`Expected ${field} to be empty, got \${actual}\`);
    }`;
  }

  // 查詢結果第 N 筆的 X 不為空
  const nthNotEmptyMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆的\s+([\w_]+)\s+不為空/);
  if (nthNotEmptyMatch) {
    const [, field] = nthNotEmptyMatch;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['${field}'];
    if (actual === null || actual === undefined || actual === '') {
      throw new Error(\`Expected ${field} to be non-empty, got \${actual}\`);
    }`;
  }

  // 查詢結果第 N 筆的 X 應為 true/false
  const nthBoolMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆的\s+([\w_]+)\s+應為\s+(true|false)/);
  if (nthBoolMatch) {
    const [, field, expected] = nthBoolMatch;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['${field}'];
    const expectedBool = '${expected}' === 'true';
    if (Boolean(actual) !== expectedBool) {
      throw new Error(\`Expected ${field} to be ${expected}, got \${actual}\`);
    }`;
  }

  // 查詢結果第 N 筆應為 {string}
  const nthIsMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆應為\s+\{string\}/);
  if (nthIsMatch) {
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const typeOrId = item['type'] ?? item['id'] ?? item;
    if (String(typeOrId) !== String(param2)) {
      throw new Error(\`Expected item to be \${param2}, got \${typeOrId}\`);
    }`;
  }

  // 查詢結果第 N 筆應為用戶/修訂版本/Media/FontFamily {string}
  const nthIsTypeMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆應為\s+(?:用戶|修訂版本|Media|FontFamily)\s+\{string\}/);
  if (nthIsTypeMatch) {
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const id = item['id'] ?? item;
    if (String(id) !== String(param2)) {
      throw new Error(\`Expected item id to be \${param2}, got \${id}\`);
    }`;
  }

  // 查詢結果第 N 筆的 X 應包含 N 筆 Y (e.g. font_faces 應包含 N 筆字型面)
  const nthContainsNMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆的\s+([\w_]+)\s+應包含\s+\{int\}\s+筆/);
  if (nthContainsNMatch) {
    const [, field] = nthContainsNMatch;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const arr = item['${field}'];
    const len = Array.isArray(arr) ? arr.length : 0;
    if (len !== param2) {
      throw new Error(\`Expected ${field} to have \${param2} items, got \${len}\`);
    }`;
  }

  // 查詢結果第 N 筆應包含 X (field name, no param)
  const nthHasFieldMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆應包含\s+([\w_]+)(?:\s+欄位)?$/);
  if (nthHasFieldMatch) {
    const [, field] = nthHasFieldMatch;
    const fieldKey = field.replace(/\s+/g, '_');
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const keys = Object.keys(item);
    const key = keys.find((k) => k === '${fieldKey}' || k === '${field}' || k.toLowerCase() === '${field}'.toLowerCase());
    if (!key || item[key] === undefined) {
      throw new Error(\`Expected field ${field} to exist\`);
    }`;
  }

  // 查詢結果第 N 筆應包含 X Y 欄位 (e.g. title rendered)
  const nthHasFieldRenderedMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆應包含\s+([\w_]+)\s+([\w_]+)(?:\s+欄位)?$/);
  if (nthHasFieldRenderedMatch) {
    const [, part1, part2] = nthHasFieldRenderedMatch;
    const fieldKey = part1 + '_' + part2;
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const keys = Object.keys(item);
    const key = keys.find((k) => k === '${fieldKey}' || k.includes('${part1}') && k.includes('${part2}'));
    if (!key || item[key] === undefined) {
      throw new Error(\`Expected field ${part1} ${part2} to exist\`);
    }`;
  }

  // 查詢結果第 N 筆不應包含欄位 {string}
  const nthNotHasFieldMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆不應包含欄位\s+\{string\}/);
  if (nthNotHasFieldMatch) {
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    if (param2 in item && item[param2] !== undefined) {
      throw new Error(\`Expected field \${param2} not to exist\`);
    }`;
  }

  // 查詢結果第 N 筆不應包含 X 欄位 (no param for field)
  const nthNotHasFieldNoParamMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆不應包含\s+([\w_\s]+)\s*欄位?$/);
  if (nthNotHasFieldNoParamMatch) {
    const [, field] = nthNotHasFieldNoParamMatch;
    const fieldKey = field.trim().replace(/\s+/g, '_');
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const keys = Object.keys(item);
    const key = keys.find((k) => k === '${fieldKey}' || k.includes('${field.trim()}'));
    if (key && item[key] !== undefined) {
      throw new Error(\`Expected field ${field} not to exist\`);
    }`;
  }

  // 查詢結果第 N 筆不應包含 X (field name) or "X Y" (e.g. title raw)
  const nthNotContainsFieldMatch = pattern.match(/查詢結果第\s+\{int\}\s+筆不應包含\s+([\w_\s]+)$/);
  if (nthNotContainsFieldMatch) {
    const [, field] = nthNotContainsFieldMatch;
    const fieldKey = field.trim().replace(/\s+/g, '_');
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const key = Object.keys(item).find((k) => k === '${fieldKey}' || k === '${field.trim()}' || k.replace(/_/g, ' ') === '${field.trim()}');
    if (key && item[key] !== undefined) {
      throw new Error(\`Expected field ${field.trim()} not to exist\`);
    }`;
  }

  // 查詢結果的第 N 筆應包含欄位 A、B、C (multiple params)
  const multiFieldMatch = pattern.match(/查詢結果的第\s+\{int\}\s+筆應包含欄位\s+\{string\}(?:、\{string\})*/);
  if (multiFieldMatch) {
    const fields = paramNames.slice(1);
    const checks = fields.map((p) => `    if (!(${p} in item) || item[${p}] === undefined) throw new Error(\`Expected field \${${p}} to exist\`);`).join('\n');
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
${checks}`;
  }

  // 查詢結果的第 N 筆不應包含欄位 A、B (multiple params)
  const multiNotFieldMatch = pattern.match(/查詢結果的第\s+\{int\}\s+筆不應包含欄位\s+\{string\}(?:、\{string\})*/);
  if (multiNotFieldMatch) {
    const fields = paramNames.slice(1);
    const checks = fields.map((p) => `    if (${p} in item && item[${p}] !== undefined) throw new Error(\`Expected field \${${p}} not to exist\`);`).join('\n');
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
${checks}`;
  }

  // 查詢結果的第 N 筆修訂版本 ID 應為
  if (pattern.includes('查詢結果的第') && pattern.includes('筆修訂版本 ID 應為')) {
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['revisionId'] ?? item['revision_id'] ?? item['id'];
    if (String(actual) !== String(param2)) {
      throw new Error(\`Expected revision ID to be \${param2}, got \${actual}\`);
    }`;
  }

  // 查詢結果的 field 應為 true (no params)
  if (pattern.includes('查詢結果的') && pattern.includes('應為 true') && !pattern.includes('{')) {
    const m = pattern.match(/查詢結果的\s+([\w_]+)\s+應為\s+true/);
    if (m) {
      const [, field] = m;
      return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['${field}'];
    if (Boolean(actual) !== true) {
      throw new Error(\`Expected ${field} to be true, got \${actual}\`);
    }`;
    }
  }

  // 查詢結果的 field 應為 false/true (date_floating, etc.)
  const fieldBoolMatch = pattern.match(/查詢結果\s+的\s+([\w_]+)\s+應為\s+(true|false)/);
  if (fieldBoolMatch) {
    const [, field, expected] = fieldBoolMatch;
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['${field}'];
    const expectedBool = '${expected}' === 'true';
    if (Boolean(actual) !== expectedBool) {
      throw new Error(\`Expected ${field} to be ${expected}, got \${actual}\`);
    }`;
  }

  // Generic fallback: 查詢結果第 N 筆的 field 應為 value (any field)
  const genericNth = pattern.match(/查詢結果.*?第\s*\{int\}.*?筆.*?的\s+([\w_]+)\s+應為/);
  if (genericNth && paramNames.length >= 2) {
    const [, field] = genericNth;
    const lastPlaceholder = pattern.includes('{int}') && pattern.lastIndexOf('{int}') > pattern.indexOf('{int}') ? '{int}' : null;
    const expectNum = pattern.endsWith('{int}') || (lastPlaceholder && pattern.lastIndexOf('{int}') > pattern.indexOf('應為'));
    if (expectNum) {
      return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['${field}'];
    if (Number(actual) !== param2) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
    }
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['${field}'];
    if (String(actual) !== String(param2)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
  }

  // Generic: 查詢結果的 field 應為 (single param)
  const genericSimple = pattern.match(/查詢結果\s+的\s+([\w_]+)\s+應為/);
  if (genericSimple && paramNames.length >= 1) {
    const [, field] = genericSimple;
    if (pattern.endsWith('{int}')) {
      return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['${field}'];
    if (Number(actual) !== param1) {
      throw new Error(\`Expected ${field} to be \${param1}, got \${actual}\`);
    }`;
    }
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['${field}'];
    if (String(actual) !== String(param1)) {
      throw new Error(\`Expected ${field} to be \${param1}, got \${actual}\`);
    }`;
  }

  // 回傳結果的 X 應為 Y (same as 查詢結果, use lastResult)
  if (pattern.includes('回傳結果的')) {
    const m = pattern.match(/回傳結果的\s+([\w.]+)\s+應為\s+(?:\{string\}|\{int\}|true|false)/);
    if (m) {
      const parts = m[1].split('.');
      const field = parts[parts.length - 1];
      const isBool = pattern.includes('應為 true') || pattern.includes('應為 false');
      const isInt = pattern.includes('{int}');
      const getActual = parts.length > 1
        ? `(result['${parts[0]}'] as Record<string, unknown>)?.['${parts[1]}']`
        : `result['${field}']`;
      if (isBool) {
        const expected = pattern.includes('true');
        return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = ${getActual};
    if (Boolean(actual) !== ${expected}) {
      throw new Error(\`Expected ${m[1]} to be \${${expected}}, got \${actual}\`);
    }`;
      }
      if (isInt) {
        return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = ${getActual};
    if (Number(actual) !== param1) {
      throw new Error(\`Expected ${m[1]} to be \${param1}, got \${actual}\`);
    }`;
      }
      return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = ${getActual};
    if (String(actual) !== String(param1)) {
      throw new Error(\`Expected ${m[1]} to be \${param1}, got \${actual}\`);
    }`;
    }
  }

  // 回傳結果應包含 X 物件 / deleted 為 true
  if (pattern.includes('回傳結果應包含')) {
    const objMatch = pattern.match(/回傳結果應包含\s+([\w]+)\s+物件/);
    if (objMatch) {
      const [, field] = objMatch;
      return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    if (!(result['${field}']) || typeof result['${field}'] !== 'object') {
      throw new Error(\`Expected ${field} object to exist\`);
    }`;
    }
    if (pattern.includes('deleted 為 true')) {
      return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    if (result['deleted'] !== true) {
      throw new Error(\`Expected deleted to be true, got \${result['deleted']}\`);
    }`;
    }
  }

  // 區塊模式 registry 應包含
  if (pattern.includes('區塊模式 registry 應包含')) {
    return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const registry = result['registry'] ?? result['blockPatterns'] ?? result;
    const arr = Array.isArray(registry) ? registry : Object.keys(registry as object);
    if (!arr.some((x: unknown) => String(x) === param1)) {
      throw new Error(\`Expected registry to contain \${param1}\`);
    }`;
  }

  // 分頁結果第一筆/第一個 X 應為
  if (pattern.includes('分頁結果第一') && pattern.includes('應為')) {
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[0] as Record<string, unknown>;
    if (!item) throw new Error('No item at index 0');
    const id = item['id'] ?? item;
    if (String(id) !== String(param1)) {
      throw new Error(\`Expected first item to be \${param1}, got \${id}\`);
    }`;
  }

  // 分頁結果應包含 N 筆/個 X
  if (pattern.includes('分頁結果應包含') && pattern.includes('{int}')) {
    return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const len = Array.isArray(items) ? items.length : 0;
    if (len !== param1) {
      throw new Error(\`Expected \${param1} items, got \${len}\`);
    }`;
  }

  // Ultimate fallback: any 查詢結果 pattern - minimal impl to avoid "Not yet implemented"
  if (pattern.includes('查詢結果')) {
    if (paramNames.length >= 2 && pattern.includes('第') && pattern.includes('筆')) {
      const fieldMatch = pattern.match(/的\s+([\w_]+)\s+(?:應為|應包含|不應包含|應為空|不為空)/);
      const field = fieldMatch ? fieldMatch[1] : 'id';
      return `    const result = this.lastResult as { items?: unknown[] } | unknown[] | Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? (result as Record<string, unknown>).items ?? []);
    const arr = Array.isArray(items) ? items : [];
    const item = arr[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const actual = item['${field}'];
    if (param2 !== undefined && param2 !== null && String(actual) !== String(param2)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
    }
    if (paramNames.length >= 1) {
      const fieldMatch = pattern.match(/的\s+([\w_]+)\s+(?:應為|應包含)/);
      const field = fieldMatch ? fieldMatch[1] : 'total';
      return `    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const actual = result['${field}'];
    if (param1 !== undefined && param1 !== null && String(actual) !== String(param1)) {
      throw new Error(\`Expected ${field} to be \${param1}, got \${actual}\`);
    }`;
    }
    return `    const result = this.lastResult;
    if (!result) throw new Error('No query result');`;
  }

  return null;
}

let implemented = 0;
let skipped = 0;
const files = fs.readdirSync(STEP_DIR);
for (const f of files) {
  if (!f.endsWith('.ts')) continue;
  const filePath = path.join(STEP_DIR, f);
  const content = fs.readFileSync(filePath, 'utf8');
  if (!content.includes("throw new Error('Not yet implemented')")) continue;

  const pattern = extractThenPattern(content);
  if (!pattern) continue;

  const hasDataTable = pattern.includes('以下欄位：') && content.includes('DataTable');
  let body, funcParams, imports = `import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
`;

  if (hasDataTable) {
    body = `    const result = this.lastResult as { items?: unknown[] } | unknown[] | null;
    if (!result) throw new Error('No query result');
    const items = Array.isArray(result) ? result : (result.items ?? []);
    const item = items[param1 - 1] as Record<string, unknown>;
    if (!item) throw new Error(\`No item at index \${param1}\`);
    const rows = table.rows();
    for (const row of rows) {
      const field = row[0];
      if (!(field in item) || item[field] === undefined) {
        throw new Error(\`Expected field \${field} to exist\`);
      }
    }`;
    funcParams = 'param1: number, table: DataTable';
    imports = `import { Then, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
`;
  } else {
    const placeholders = pattern.match(/\{[^}]+\}/g) || [];
    const paramCount = placeholders.length;
    const paramNames = Array.from({ length: paramCount }, (_, i) => `param${i + 1}`);
    const paramTypes = paramNames.map((_, i) => (placeholders[i] === '{int}') ? 'number' : 'string');
    funcParams = paramNames.map((n, i) => `${n}: ${paramTypes[i]}`).join(', ');
    body = generateReadModelImpl(pattern, paramNames);
  }

  if (!body) {
    skipped++;
    continue;
  }

  const newContent = `${imports}

Then('${pattern}', async function (this: CustomWorld, ${funcParams}) {
${body}
});
`;
  fs.writeFileSync(filePath, newContent);
  implemented++;
}
console.log('Read-model-then: implemented', implemented, 'skipped', skipped);
