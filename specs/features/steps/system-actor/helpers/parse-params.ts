/**
 * 解析 When 步驟的參數字串，例如：
 * requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "My App"
 * requester_id 為空，name 為 "My App"
 */
export function parseParamString(paramStr: string): Record<string, string | null> {
  const result: Record<string, string | null> = {};
  // key 為 "value" or key 為空
  const regex = /(\w+)\s*為\s*(?:"([^"]*)"|空)/g;
  let m;
  while ((m = regex.exec(paramStr)) !== null) {
    const [, key, value] = m;
    result[key] = value !== undefined ? value : null;
  }
  // key 為匿名
  const anonRe = /(\w+)\s+為\s*匿名/g;
  while ((m = anonRe.exec(paramStr)) !== null) {
    result[m[1]] = null;
  }
  return result;
}

export type ParamValue = string | number | boolean | string[] | null;

/**
 * 解析 Posts 領域的參數字串，支援多種格式：
 * - key "value"
 * - key value (數字、true/false)
 * - key [] 或 key ["x", "y"]
 * - key 未提供 / key 未指定
 * - key 為 201 個字的字串（特殊）
 */
export function parsePostParams(paramStr: string): Record<string, ParamValue> {
  const result: Record<string, ParamValue> = {};

  // key "value" 或 key "value with spaces"
  const quotedRe = /(\w+)\s+"((?:[^"\\]|\\.)*)"/g;
  let m;
  while ((m = quotedRe.exec(paramStr)) !== null) {
    result[m[1]] = m[2];
  }

  // key [] 或 key ["x", "y", "z"]
  const arrayRe = /(\w+)\s+\[([^\]]*)\]/g;
  while ((m = arrayRe.exec(paramStr)) !== null) {
    if (m[2].trim() === '') {
      result[m[1]] = [];
    } else {
      const items = m[2].split(',').map((s) => s.trim().replace(/^"|"$/g, ''));
      result[m[1]] = items;
    }
  }

  // key 未提供 / key 未指定
  if (/\w+\s+未提供/.test(paramStr)) {
    const unprovidedRe = /(\w+)\s+未提供/g;
    while ((m = unprovidedRe.exec(paramStr)) !== null) {
      result[m[1]] = null;
    }
  }
  if (/\w+\s+未指定/.test(paramStr)) {
    const unspecifiedRe = /(\w+)\s+未指定/g;
    while ((m = unspecifiedRe.exec(paramStr)) !== null) {
      result[m[1]] = null;
    }
  }

  // key 為匿名
  if (/\w+\s+為\s*匿名/.test(paramStr)) {
    const anonRe = /(\w+)\s+為\s*匿名/g;
    while ((m = anonRe.exec(paramStr)) !== null) {
      result[m[1]] = null;
    }
  }

  // key 0 或 key 123 或 key true 或 key false（不與 quoted 重複）
  const simpleRe = /(\w+)\s+(0|\d+|true|false)(?=\s*[，,]|$)/g;
  while ((m = simpleRe.exec(paramStr)) !== null) {
    if (result[m[1]] === undefined) {
      if (m[2] === 'true') result[m[1]] = true;
      else if (m[2] === 'false') result[m[1]] = false;
      else result[m[1]] = parseInt(m[2], 10);
    }
  }

  return result;
}

/** Alias for page params - reuses post param parsing (author, status, parent, etc.) */
export function parsePageParams(paramStr: string): Record<string, ParamValue> {
  return parsePostParams(paramStr);
}
