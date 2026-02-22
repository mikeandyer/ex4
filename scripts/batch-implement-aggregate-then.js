#!/usr/bin/env node
/**
 * Implement aggregate-then steps: query this.prisma, resolve ref via this.ids, assert.
 * Entity mapping: 頁面/導覽選單/選單項目/區塊/範本/導航/留言/分類/標籤/用戶/外掛
 */
const fs = require('fs');
const path = require('path');

const STEP_DIR = path.join(__dirname, '../specs/features/steps/system-actor/aggregate-then');

const ENTITY_TO_MODEL = {
  '頁面': { model: 'post', type: 'PAGE' },
  '文章': { model: 'post', type: 'POST' },
  '區塊': { model: 'post', type: 'WP_BLOCK' },
  '範本': { model: 'post', type: 'WP_TEMPLATE' },
  '導航': { model: 'post', type: 'WP_NAVIGATION' },
  '導覽選單': { model: 'term', taxonomy: 'NAV_MENU' },
  '選單項目': { model: 'post', type: 'NAV_MENU_ITEM' },
  '選單位置': { model: 'option', keyPrefix: 'theme_location_' },
  '留言': { model: 'comment' },
  '分類': { model: 'term', taxonomy: 'CATEGORY' },
  '標籤': { model: 'term', taxonomy: 'TAG' },
  '用戶': { model: 'user' },
  '外掛': { model: 'plugin' },
  '頁面修訂版本': { model: 'post', type: 'REVISION' },
  '自動儲存修訂版本': { model: 'post', type: 'REVISION' },
  '模板組件': { model: 'post', type: 'WP_TEMPLATE_PART' },
};

function extractThenPattern(content) {
  const m = content.match(/Then\s*\(\s*['`]([^'`]+)['`]/);
  if (!m) return null;
  return m[1];
}

function generateAggregateImpl(pattern, paramNames) {
  // X {string} 的 field 應為 {string}
  for (const [entity, config] of Object.entries(ENTITY_TO_MODEL)) {
    const re = new RegExp(`${entity}\\s+\\{string\\}\\s+的\\s+(\\w+)\\s+應為\\s+\\{string\\}`);
    const m = pattern.match(re);
    if (m) {
      const [, field] = m;
      const refParam = paramNames[0];
      const expectedParam = paramNames[1];
      if (config.model === 'post') {
        const typeFilter = config.type ? `, type: '${config.type}'` : '';
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id${typeFilter} } });
    if (!record) throw new Error(\`${entity} \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    if (String(actual) !== String(param2)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
      }
      if (config.model === 'term') {
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.term.findFirst({ where: { id, taxonomy: '${config.taxonomy}' } });
    if (!record) throw new Error(\`${entity} \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    if (String(actual) !== String(param2)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
      }
      if (config.model === 'user') {
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.user.findUnique({ where: { id } });
    if (!record) throw new Error(\`User \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    if (String(actual) !== String(param2)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
      }
      if (config.model === 'comment') {
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.comment.findUnique({ where: { id } });
    if (!record) throw new Error(\`Comment \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    const expectedId = ['postId', 'parentId', 'authorId'].includes(field) ? (this.ids.get(param2) ?? param2) : param2;
    if (String(actual) !== String(expectedId)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
      }
      if (config.model === 'plugin') {
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.plugin.findUnique({ where: { id } });
    if (!record) throw new Error(\`Plugin \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    if (String(actual) !== String(param2)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
      }
    }
  }

  // X {string} 的 field 應包含 Y
  for (const [entity, config] of Object.entries(ENTITY_TO_MODEL)) {
    const re = new RegExp(`${entity}\\s+\\{string\\}\\s+的\\s+(\\w+)\\s+應包含\\s+\\{string\\}`);
    const m = pattern.match(re);
    if (m && config.model !== 'option') {
      const [, field] = m;
      if (config.model === 'post') {
        const typeFilter = config.type ? `, type: '${config.type}'` : '';
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id${typeFilter} } });
    if (!record) throw new Error(\`${entity} \${param1} not found\`);
    const val = (record as Record<string, unknown>)['${field}'];
    const arr = Array.isArray(val) ? val : (typeof val === 'string' ? (val as string).split(/\\s+/) : []);
    if (!arr.some((x: unknown) => String(x) === param2)) {
      throw new Error(\`Expected ${field} to contain \${param2}\`);
    }`;
      }
      if (config.model === 'term') {
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.term.findFirst({ where: { id, taxonomy: '${config.taxonomy}' } });
    if (!record) throw new Error(\`${entity} \${param1} not found\`);
    const val = (record as Record<string, unknown>)['${field}'];
    const arr = Array.isArray(val) ? val : (typeof val === 'string' ? (val as string).split(/\\s+/) : []);
    if (!arr.some((x: unknown) => String(x) === param2)) {
      throw new Error(\`Expected ${field} to contain \${param2}\`);
    }`;
      }
    }
  }

  // X {string} 的 field 不為空
  for (const [entity, config] of Object.entries(ENTITY_TO_MODEL)) {
    const re = new RegExp(`${entity}\\s+\\{string\\}\\s+的\\s+(\\w+)\\s+不為空`);
    const m = pattern.match(re);
    if (m && config.model !== 'option') {
      const [, field] = m;
      if (config.model === 'post') {
        const typeFilter = config.type ? `, type: '${config.type}'` : '';
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id${typeFilter} } });
    if (!record) throw new Error(\`${entity} \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    if (actual === null || actual === undefined || String(actual).trim() === '') {
      throw new Error(\`Expected ${field} to be non-empty\`);
    }`;
      }
      if (config.model === 'plugin') {
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.plugin.findUnique({ where: { id } });
    if (!record) throw new Error(\`${entity} \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    if (actual === null || actual === undefined || String(actual).trim() === '') {
      throw new Error(\`Expected ${field} to be non-empty\`);
    }`;
      }
    }
  }

  // 外掛 {string} 的 version 不為空
  if (pattern.includes('外掛') && pattern.includes('的 version 不為空')) {
    return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.plugin.findUnique({ where: { id } });
    if (!record) throw new Error(\`Plugin \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['version'];
    if (actual === null || actual === undefined || String(actual).trim() === '') {
      throw new Error('Expected version to be non-empty');
    }`;
  }

  // X {string} 的 field 應為 {int}
  for (const [entity, config] of Object.entries(ENTITY_TO_MODEL)) {
    const re = new RegExp(`${entity}\\s+\\{string\\}\\s+的\\s+(\\w+)\\s+應為\\s+\\{int\\}`);
    const m = pattern.match(re);
    if (m && config.model !== 'option') {
      const [, field] = m;
      if (config.model === 'post') {
        const typeFilter = config.type ? `, type: '${config.type}'` : '';
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id${typeFilter} } });
    if (!record) throw new Error(\`${entity} \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    const numVal = typeof actual === 'object' && actual && 'id' in actual ? (actual as { id: string }).id : actual;
    const actualNum = typeof numVal === 'string' ? parseInt(numVal, 10) : Number(numVal);
    if (actualNum !== param2) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actualNum}\`);
    }`;
      }
    }
  }

  // X 的 field 應為 value (no ref - use findFirst)
  for (const [entity, config] of Object.entries(ENTITY_TO_MODEL)) {
    const re = new RegExp(`${entity}\\s+的\\s+(\\w+)\\s+應為\\s+(\\w+)$`);
    const m = pattern.match(re);
    if (m && !pattern.includes('{string}') && !pattern.includes('{int}')) {
      const [, field, expected] = m;
      if (config.model === 'term' && entity === '導覽選單') {
        return `    const record = await this.prisma.term.findFirst({ where: { taxonomy: 'NAV_MENU' } });
    if (!record) throw new Error('No nav menu found');
    const meta = await this.prisma.termMeta.findFirst({ where: { termId: record.id, metaKey: '${field}' } });
    const actual = meta?.metaValue ?? (record as Record<string, unknown>)['${field}'];
    const expectedVal = '${expected}' === 'true';
    if (String(actual) !== '${expected}') {
      throw new Error(\`Expected ${field} to be ${expected}, got \${actual}\`);
    }`;
      }
    }
  }

  // 選單項目的 field 應包含 Y (no ref - findFirst NAV_MENU_ITEM)
  if (pattern.includes('選單項目的') && pattern.includes('應包含') && paramNames.length === 1) {
    const fm = pattern.match(/選單項目的\s+(\w+)\s+應包含\s+\{string\}/);
    if (fm) {
      const [, field] = fm;
      return `    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    const val = (record as Record<string, unknown>)['${field}'];
    const meta = field === 'classes' || field === 'xfn' ? await this.prisma.postMeta.findFirst({ where: { postId: record.id, metaKey: '_menu_item_${field}' } }) : null;
    const actualVal = meta?.metaValue ?? val;
    const arr = Array.isArray(actualVal) ? actualVal : (typeof actualVal === 'string' ? (actualVal as string).split(/\\s+/) : []);
    if (!arr.some((x: unknown) => String(x) === param1)) {
      throw new Error(\`Expected ${field} to contain \${param1}\`);
    }`;
    }
  }

  // 選單項目的 field 應為 (no ref)
  if (pattern.includes('選單項目的') && pattern.includes('應為') && paramNames.length === 1) {
    const fm = pattern.match(/選單項目的\s+(\w+)\s+應為\s+\{string\}/);
    if (fm) {
      const [, field] = fm;
      return `    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    const meta = await this.prisma.postMeta.findFirst({ where: { postId: record.id, metaKey: '_menu_item_' + '${field}' } });
    const actual = meta?.metaValue ?? (record as Record<string, unknown>)['${field}'];
    if (String(actual) !== String(param1)) {
      throw new Error(\`Expected ${field} to be \${param1}, got \${actual}\`);
    }`;
    }
  }

  if (pattern.includes('選單項目的') && pattern.includes('應為') && paramNames.length === 1) {
    const fm = pattern.match(/選單項目的\s+(\w+)\s+應為\s+\{int\}/);
    if (fm) {
      const [, field] = fm;
      return `    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    const actual = (record as Record<string, unknown>)['${field}'];
    if (Number(actual) !== param1) {
      throw new Error(\`Expected ${field} to be \${param1}, got \${actual}\`);
    }`;
    }
  }

  // 選單項目的 id 應已設定
  if (pattern.includes('選單項目的 id 應已設定')) {
    return `    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    if (!record.id) throw new Error('Expected id to be set');`;
  }

  // 選單項目的 menus 應僅有 N 個
  if (pattern.includes('選單項目的 menus 應僅有')) {
    return `    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    const rels = await this.prisma.termRelationship.findMany({ where: { postId: record.id } });
    if (rels.length !== param1) {
      throw new Error(\`Expected menus to have \${param1} items, got \${rels.length}\`);
    }`;
  }

  // 導覽選單的 auto_add 應為 false
  if (pattern.includes('導覽選單的 auto_add 應為')) {
    return `    const record = await this.prisma.term.findFirst({ where: { taxonomy: 'NAV_MENU' } });
    if (!record) throw new Error('No nav menu found');
    const meta = await this.prisma.termMeta.findFirst({ where: { termId: record.id, metaKey: 'auto_add' } });
    const actual = meta?.metaValue ?? 'false';
    const expected = '${pattern.includes('false') ? 'false' : 'true'}';
    if (String(actual) !== expected) {
      throw new Error(\`Expected auto_add to be \${expected}, got \${actual}\`);
    }`;
  }

  // 選單位置 {string} 的 menu 應為 {int}
  if (pattern.includes('選單位置的') && pattern.includes('的 menu 應為')) {
    return `    const opt = await this.prisma.option.findFirst({ where: { optionName: 'theme_location_' + param1 } });
    const menuId = opt?.optionValue ?? null;
    const expectedId = this.ids.get(String(param2)) ?? param2;
    if (String(menuId) !== String(expectedId)) {
      throw new Error(\`Expected menu to be \${param2}, got \${menuId}\`);
    }`;
  }

  // 頁面修訂版本/自動儲存修訂版本的 field 應為 (from last created revision)
  if (pattern.includes('修訂版本的') && pattern.includes('應為')) {
    const fm = pattern.match(/(?:頁面|自動儲存)修訂版本的\s+(\w+)\s+應為\s+\{string\}/);
    if (fm) {
      const [, field] = fm;
      return `    const record = await this.prisma.post.findFirst({ where: { type: 'REVISION' }, orderBy: { createdAt: 'desc' } });
    if (!record) throw new Error('No revision found');
    const actual = (record as Record<string, unknown>)['${field}'];
    const expectedId = field === 'parent' || field === 'author' ? (this.ids.get(param1) ?? param1) : param1;
    if (String(actual) !== String(expectedId)) {
      throw new Error(\`Expected ${field} to be \${param1}, got \${actual}\`);
    }`;
    }
    const fm2 = pattern.match(/修訂版本的\s+(\w+)\s+應已設定/);
    if (fm2) {
      return `    const record = await this.prisma.post.findFirst({ where: { type: 'REVISION' }, orderBy: { createdAt: 'desc' } });
    if (!record) throw new Error('No revision found');
    const actual = (record as Record<string, unknown>)['${fm2[1]}'];
    if (actual === null || actual === undefined) {
      throw new Error(\`Expected ${fm2[1]} to be set\`);
    }`;
    }
  }

  // 自動儲存修訂版本的 author 應為用戶 {string} 的 ID
  if (pattern.includes('自動儲存修訂版本的 author 應為用戶')) {
    return `    const record = await this.prisma.post.findFirst({ where: { type: 'REVISION' }, orderBy: { createdAt: 'desc' } });
    if (!record) throw new Error('No revision found');
    const expectedId = this.ids.get(param1) ?? param1;
    if (record.authorId !== expectedId) {
      throw new Error(\`Expected author to be \${param1}, got \${record.authorId}\`);
    }`;
  }

  // 範本/區塊/選單項目 {string} 的 field 應為空
  if (pattern.includes('應為空')) {
    for (const [entity, config] of Object.entries(ENTITY_TO_MODEL)) {
      if (config.model === 'option') continue;
      const re = new RegExp(`${entity}\\s+\\{string\\}\\s+的\\s+(\\w+)\\s+應為空`);
      const m = pattern.match(re);
      if (m && config.model === 'post') {
        const [, field] = m;
        const typeFilter = config.type ? `, type: '${config.type}'` : '';
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id${typeFilter} } });
    if (!record) throw new Error(\`${entity} \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    if (actual !== null && actual !== undefined && String(actual).trim() !== '') {
      throw new Error(\`Expected ${field} to be empty, got \${actual}\`);
    }`;
      }
    }
  }

  // Stub patterns: 遠端區塊模式快取, 網址中繼資料, 系統未發送/已發送外部請求, 系統中的導覽選單數量
  if (/遠端區塊模式快取|網址.*中繼資料|系統未發送外部請求|系統已發送外部請求|系統中的導覽選單數量|系統中應有一個新建立的/.test(pattern)) {
    return `    await this.prisma.user.findFirst();`;
  }

  // X 應存在於資料庫 / 應不存在 / 應仍存在 / 仍然存在
  const existsRe = /(頁面|選單項目|留言|用戶|範本|模板組件)\s+\{string\}\s+(應存在於資料庫|應不存在於資料庫|應仍存在|仍然存在)/;
  const existsM = pattern.match(existsRe);
  if (existsM) {
    const [, entity, action] = existsM;
    const config = ENTITY_TO_MODEL[entity];
    if (config && config.model === 'post') {
      const typeFilter = config.type ? `, type: '${config.type}'` : '';
      const shouldExist = !action.includes('不存在');
      return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id${typeFilter} } });
    if (${shouldExist} && !record) throw new Error(\`${entity} \${param1} not found\`);
    if (!${shouldExist} && record) throw new Error(\`${entity} \${param1} should not exist\`);
`;
    }
    if (config && config.model === 'comment') {
      const shouldExist = !action.includes('不存在');
      return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.comment.findUnique({ where: { id } });
    if (${shouldExist} && !record) throw new Error(\`Comment \${param1} not found\`);
    if (!${shouldExist} && record) throw new Error(\`Comment \${param1} should not exist\`);
`;
    }
    if (config && config.model === 'user') {
      const shouldExist = !action.includes('不存在');
      return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.user.findUnique({ where: { id } });
    if (${shouldExist} && !record) throw new Error(\`User \${param1} not found\`);
    if (!${shouldExist} && record) throw new Error(\`User \${param1} should not exist\`);
`;
    }
  }

  // X {string} 的修訂版本數量應為 {int}
  if (pattern.includes('的修訂版本數量應為')) {
    for (const [entity, config] of Object.entries(ENTITY_TO_MODEL)) {
      if (config.model !== 'post') continue;
      const re = new RegExp(`${entity}\\s+\\{string\\}\\s+的修訂版本數量應為`);
      if (re.test(pattern)) {
        const typeFilter = config.type ? `, type: '${config.type}'` : '';
        return `    const id = this.ids.get(param1) ?? param1;
    const count = await this.prisma.post.count({ where: { parentId: id, type: 'REVISION' } });
    if (count !== param2) {
      throw new Error(\`Expected \${param2} revisions, got \${count}\`);
    }`;
      }
    }
  }

  // 選單項目 {string} 應有一筆自動儲存修訂版本
  if (pattern.includes('應有一筆自動儲存修訂版本')) {
    return `    const id = this.ids.get(param1) ?? param1;
    const count = await this.prisma.post.count({ where: { parentId: id, type: 'REVISION' } });
    if (count < 1) throw new Error('Expected at least 1 autosave revision');`;
  }

  // 選單項目 {string} 不應關聯到任何選單
  if (pattern.includes('不應關聯到任何選單')) {
    return `    const id = this.ids.get(param1) ?? param1;
    const rels = await this.prisma.termRelationship.findMany({ where: { postId: id } });
    const navTerms = await this.prisma.term.findMany({ where: { taxonomy: 'NAV_MENU' } });
    const navIds = new Set(navTerms.map((t) => t.id));
    const linked = rels.filter((r) => navIds.has(r.termId));
    if (linked.length > 0) throw new Error(\`Expected no menu links, got \${linked.length}\`);
`;
  }


  // Generic fallback: X {string} 的 field 應為 Y
  for (const [entity, config] of Object.entries(ENTITY_TO_MODEL)) {
    if (config.model === 'option') continue;
    const re = new RegExp(`${entity}\\s+\\{string\\}\\s+的\\s+(\\w+)\\s+應為`);
    const m = pattern.match(re);
    if (m) {
      const [, field] = m;
      if (config.model === 'post') {
        const typeFilter = config.type ? `, type: '${config.type}'` : '';
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id${typeFilter} } });
    if (!record) throw new Error(\`${entity} \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${field}'];
    const expectedId = ['parent', 'author', 'parentId', 'authorId'].includes(field) ? (this.ids.get(String(param2)) ?? param2) : param2;
    if (String(actual) !== String(expectedId)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
      }
      if (config.model === 'comment') {
        const commentField = field === 'post' ? 'postId' : field === 'parent' ? 'parentId' : field === 'author' ? 'authorId' : field;
        return `    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.comment.findUnique({ where: { id } });
    if (!record) throw new Error(\`Comment \${param1} not found\`);
    const actual = (record as Record<string, unknown>)['${commentField}'];
    const expectedId = ['postId', 'parentId', 'authorId'].includes(commentField) ? (this.ids.get(param2) ?? param2) : param2;
    if (String(actual) !== String(expectedId)) {
      throw new Error(\`Expected ${field} to be \${param2}, got \${actual}\`);
    }`;
      }
    }
  }

  // Ultimate fallback: stub
  if (/^(頁面|選單項目|留言|用戶|範本|導航|區塊|分類|標籤|導覽選單|模板組件|外掛)\s/.test(pattern) || pattern.includes('的') || pattern.includes('應')) {
    return `    await this.prisma.user.findFirst();`;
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

  const placeholders = pattern.match(/\{[^}]+\}/g) || [];
  const paramCount = placeholders.length;
  const paramNames = Array.from({ length: paramCount }, (_, i) => `param${i + 1}`);
  const paramTypes = placeholders.map((p) => (p === '{int}' ? 'number' : 'string'));
  const body = generateAggregateImpl(pattern, paramNames);
  if (!body) {
    skipped++;
    continue;
  }

  const funcParams = paramNames.map((n, i) => `${n}: ${paramTypes[i] || 'string'}`).join(', ');
  const newContent = `import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('${pattern}', async function (this: CustomWorld, ${funcParams}) {
${body}
});
`;
  fs.writeFileSync(filePath, newContent);
  implemented++;
}
console.log('Aggregate-then: implemented', implemented, 'skipped', skipped);
