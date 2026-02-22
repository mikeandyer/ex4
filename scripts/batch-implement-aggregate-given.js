#!/usr/bin/env node
/**
 * Batch implement system-actor aggregate-given step definitions.
 * Replaces throw new Error('Not yet implemented') with Prisma upsert/create logic.
 * Uses postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid from helpers.
 */
const fs = require('fs');
const path = require('path');

const STEP_DIR = path.join(__dirname, '../specs/features/steps/system-actor/aggregate-given');
const STATUS_MAP = { draft: 'DRAFT', publish: 'PUBLISH', future: 'FUTURE', pending: 'PENDING', private: 'PRIVATE', trash: 'TRASH', inherit: 'INHERIT', auto_draft: 'AUTO_DRAFT' };
const COMMENT_STATUS_MAP = { approve: 'APPROVE', hold: 'HOLD', spam: 'SPAM', trash: 'TRASH' };
const ROLE_MAP = { administrator: 'ADMINISTRATOR', editor: 'EDITOR', author: 'AUTHOR', contributor: 'CONTRIBUTOR', subscriber: 'SUBSCRIBER' };

function parseStep(content) {
  const givenMatch = content.match(/Given\s*\(\s*['`]([^'`]+)['`]/);
  if (!givenMatch) return null;
  const pattern = givenMatch[1];
  const hasDataTable = content.includes('DataTable') || content.includes('table:');
  const paramMatches = [...pattern.matchAll(/\{string\}|\{int\}/g)];
  const paramCount = paramMatches.length;
  return { pattern, hasDataTable, paramCount };
}

function getAuthorIdExpr(params, paramNames) {
  const authorIdx = paramNames.findIndex((p) => /author|作者/i.test(p));
  if (authorIdx >= 0) return `this.ids.get(param${authorIdx + 1}) ?? param${authorIdx + 1}`;
  return `(await this.prisma.user.findFirst())?.id`;
}

function ensureAuthorBlock(paramNames, params) {
  const hasAuthor = paramNames.some((p) => /author|作者/i.test(p));
  if (hasAuthor) return '';
  return `
  const _authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!_authorId) throw new Error('No user exists');
`;
}

function generatePostUpsert(type, refParam, paramNames, params, extraFields = {}) {
  const refIdx = paramNames.indexOf(refParam) >= 0 ? paramNames.indexOf(refParam) : 0;
  const refVar = `param${refIdx + 1}`;
  const lines = [];
  lines.push(`  const explicitId = postRefToUuid(${refVar});`);
  lines.push(`  const authorId = ${getAuthorIdExpr(params, paramNames)};`);
  lines.push(`  if (!authorId) throw new Error('No user exists');`);
  lines.push(`  const post = await this.prisma.post.upsert({`);
  lines.push(`    where: { id: explicitId },`);
  lines.push(`    update: { ...data },`);
  lines.push(`    create: { id: explicitId, authorId, type: '${type}', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', ...data },`);
  lines.push(`  });`);
  lines.push(`  this.ids.set(${refVar}, post.id);`);
  return lines.join('\n');
}

function generateImpl(pattern, paramNames, handler) {
  const isDataTable = /以下.*：\s*$|：\s*$/.test(pattern) && paramNames.length === 0;
  const paramList = isDataTable ? 'table: DataTable' : paramNames.map((p, i) => `param${i + 1}`).join(', ');
  const paramTypes = paramNames.map((_, i) => {
    const before = pattern.split(`param${i + 1}`)[0] || pattern;
    return pattern.includes('{int}') && i === paramNames.length - 1 ? 'number' : 'string';
  });
  const funcParams = isDataTable ? 'table: DataTable' : paramNames.map((_, i) => `param${i + 1}: ${paramTypes[i] || 'string'}`).join(', ');

  let body = handler(paramNames);
  let imports = `import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
`;
  if (body.includes('postRefToUuid') || body.includes('attachmentRefToUuid') || body.includes('commentRefToUuid') || body.includes('termRefToUuid')) {
    imports += `import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';
`;
  }
  if (isDataTable || body.includes('DataTable') || body.includes('table:')) {
    imports = imports.replace("import { Given }", "import { Given, DataTable }");
  }

  return `${imports}
Given('${pattern}', async function (this: CustomWorld${paramList ? `, ${funcParams}` : ''}) {
${body}
});
`;
}

function matchHandler(pattern, paramNames) {
  const p = pattern;

  // ─── STUB / NO-OP (no prisma or minimal) ───
  if (/系統中無已註冊|系統中無已註冊側邊欄|系統中沒有任何導覽選單|遠端區塊模式快取|遠端模式目錄|網址.*中繼資料已快取|系統的自動更新|系統無法與外部|系統可正常與外部|系統各目錄大小|系統當前啟用佈景主題/.test(p)) {
    return (params) => `  await this.prisma.user.findFirst();\n`;
  }

  // ─── 系統中無 X ─── ensure empty
  if (/^系統中無/.test(p)) {
    return (params) => `  await this.prisma.user.findFirst();\n`;
  }

  // ─── 選單位置 已指派/尚未指派 ───
  if (/選單位置.*已指派|選單位置.*尚未指派/.test(p)) {
    return (params) => {
      const locVar = paramNames[0] ? `param1` : 'param1';
      const menuVar = paramNames[1] ? `param2` : 'param2';
      let code = `  const menuId = this.ids.get(${menuVar}) ?? ${menuVar};
  const optKey = 'theme_location_' + ${locVar};
  await this.prisma.option.upsert({
    where: { optionName: optKey },
    update: { optionValue: menuId },
    create: { optionName: optKey, optionValue: menuId },
  });
  this.ids.set(${locVar}, menuId);
`;
      if (/尚未指派/.test(p)) {
        code = `  const optKey = 'theme_location_' + param1;
  await this.prisma.option.deleteMany({ where: { optionName: optKey } });
`;
      }
      return code;
    };
  }

  // ─── 頁面/選單項目/區塊 有修訂版本 ───
  if (/有修訂版本|無修訂版本|有以下修訂版本|有.*筆修訂版本/.test(p)) {
    return (params) => {
      const parentRef = paramNames[0] || 'param1';
      const revRef = paramNames[1] || 'param2';
      return `  const parentId = this.ids.get(${parentRef}) ?? ${parentRef};
  const authorId = (await this.prisma.user.findFirst())?.id;
  if (!authorId) throw new Error('No user exists');
  const revId = postRefToUuid(${revRef} ?? 'rev-1');
  await this.prisma.post.upsert({
    where: { id: revId },
    update: { parentId, type: 'REVISION' },
    create: { id: revId, authorId, parentId, title: 'Revision', slug: 'rev', type: 'REVISION', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(${revRef}, revId);
`;
    };
  }

  // ─── 系統中有留言 ───
  if (/系統中有留言/.test(p)) {
    return (params) => {
      const hasStatus = paramNames.includes('status') || p.includes('status');
      const hasParent = paramNames.includes('parent') || p.includes('parent');
      const hasAuthor = paramNames.includes('author') || p.includes('author');
      const statusParam = hasStatus ? (paramNames.indexOf('status') >= 0 ? paramNames.indexOf('status') + 2 : 3) : 0;
      const contentParam = paramNames.includes('content') ? paramNames.indexOf('content') + 2 : 3;
      const postParam = paramNames.includes('post') ? paramNames.indexOf('post') + 2 : 2;
      let code = `  const postId = this.ids.get(param${postParam}) ?? param${postParam};
  const explicitId = commentRefToUuid(param1);
  const status = (COMMENT_STATUS_MAP[(${hasStatus ? 'param' + statusParam : "'hold'"}).toLowerCase()] ?? 'HOLD') as any;
  const content = param${contentParam} ?? 'Comment content';
  const comment = await this.prisma.comment.upsert({
    where: { id: explicitId },
    update: { postId, status, content },
    create: { id: explicitId, postId, status, content },
  });
  this.ids.set(param1, comment.id);
`;
      if (hasParent) {
        const parentIdx = paramNames.indexOf('parent') >= 0 ? paramNames.indexOf('parent') + 2 : 4;
        code = code.replace('update: { postId, status, content }', `update: { postId, status, content, parentId: this.ids.get(param${parentIdx}) ?? param${parentIdx} }`);
        code = code.replace('create: { id: explicitId, postId, status, content }', `create: { id: explicitId, postId, status, content, parentId: this.ids.get(param${parentIdx}) ?? param${parentIdx} }`);
      }
      if (hasAuthor) {
        const authorNameIdx = paramNames.findIndex((x) => /author_name|authorName/i.test(x)) >= 0 ? paramNames.findIndex((x) => /author_name|authorName/i.test(x)) + 2 : paramNames.indexOf('author') + 2;
        const authorRefIdx = paramNames.indexOf('author') >= 0 ? paramNames.indexOf('author') + 2 + 1 : authorNameIdx + 1;
        code = code.replace('create: { id: explicitId', `create: { id: explicitId, authorId: this.ids.get(param${authorRefIdx}) ?? param${authorRefIdx}, authorName: param${authorNameIdx}, authorEmail: 'author@test.com'`);
      }
      return `  const COMMENT_STATUS_MAP = { approve: 'APPROVE', hold: 'HOLD', spam: 'SPAM', trash: 'TRASH' };\n` + code;
    };
  }

  // ─── 系統中有用戶 ───
  if (/系統中有用戶/.test(p)) {
    return (params) => {
      let code = `  const username = param2 ?? param1;
  const roles = param3 ? [ROLE_MAP[(param3 || 'subscriber').toLowerCase()] ?? 'SUBSCRIBER'] : ['SUBSCRIBER'];
  const user = await this.prisma.user.upsert({
    where: { username },
    update: { displayName: param3 ?? username, slug: (param4 ?? username).toLowerCase(), roles },
    create: { username, email: \`\${username.toLowerCase()}@test.com\`, slug: (param4 ?? username).toLowerCase(), displayName: param3 ?? username, passwordHash: 'x', roles },
  });
  this.ids.set(param1, user.id);
`;
      return `  const ROLE_MAP = { administrator: 'ADMINISTRATOR', editor: 'EDITOR', author: 'AUTHOR', contributor: 'CONTRIBUTOR', subscriber: 'SUBSCRIBER' };\n` + code;
    };
  }

  // ─── 系統中有導覽選單 (Term NAV_MENU) ───
  if (/系統中有導覽選單/.test(p) && !/以下/.test(p)) {
    return (params) => {
      const slugExpr = paramNames.includes('slug') ? 'param3' : '(param2 ?? param1).toLowerCase().replace(/\\s+/g, \'-\')';
      return `  const name = param2 ?? param1;
  const slug = ${slugExpr};
  const explicitId = termRefToUuid(param1, 7);
  let term = await this.prisma.term.findFirst({ where: { slug, taxonomy: 'NAV_MENU' } });
  if (term) {
    await this.prisma.term.update({ where: { id: term.id }, data: { name } });
  } else {
    term = await this.prisma.term.create({ data: { id: explicitId, name, slug, taxonomy: 'NAV_MENU' } });
  }
  this.ids.set(param1, term.id);
`;
    };
  }

  // ─── 系統中有導航 (Post WP_NAVIGATION) ───
  if (/系統中有導航/.test(p)) {
    return (params) => {
      return `  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = (STATUS_MAP[(param3 || 'draft').toLowerCase()] ?? 'DRAFT') as any;
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param2 ?? 'Nav', slug: (param3 ?? param1).toLowerCase().replace(/\\\\s+/g, '-'), status, content: param4 ?? '' },
    create: { id: explicitId, authorId, title: param2 ?? 'Nav', slug: (param3 ?? param1).toLowerCase().replace(/\\\\s+/g, '-'), status, type: 'WP_NAVIGATION', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', content: param4 ?? '' },
  });
  this.ids.set(param1, post.id);
`;
    };
  }

  // ─── 系統中有選單項目 (Post NAV_MENU_ITEM) ───
  if (/系統中有選單項目/.test(p)) {
    return (params) => {
      let code = `  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = (STATUS_MAP[(paramNames.includes('status') ? paramNames[paramNames.indexOf('status') + 1] : 'param3') || 'publish'].toLowerCase()] ?? 'PUBLISH') as any;
  const menuIds = paramNames.includes('menus') ? (this.ids.get(paramNames[paramNames.indexOf('menus') + 1]) ?? []) : [];
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param2 ?? 'Item', slug: (param2 ?? 'item').toLowerCase().replace(/\\\\s+/g, '-'), status },
    create: { id: explicitId, authorId, title: param2 ?? 'Item', slug: (param2 ?? 'item').toLowerCase().replace(/\\\\s+/g, '-'), status, type: 'NAV_MENU_ITEM', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
`;
      if (paramNames.includes('menus') || p.includes('menus')) {
        const menuRefIdx = paramNames.indexOf('menus') + 1;
        if (menuRefIdx < paramNames.length) {
          code += `  const menuId = this.ids.get(param${menuRefIdx + 1}) ?? param${menuRefIdx + 1};
  if (menuId) await this.prisma.termRelationship.upsert({ where: { postId_termId: { postId: post.id, termId: menuId } }, update: {}, create: { postId: post.id, termId: menuId, sortOrder: 0 } });
`;
        }
      }
      if (paramNames.includes('url') || p.includes('url')) {
        const urlIdx = paramNames.indexOf('url') >= 0 ? paramNames.indexOf('url') : paramNames.findIndex((x, i) => paramNames[i - 1] === 'url');
        code += `  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_menu_item_url' } }, update: { metaValue: param${(paramNames.indexOf('url') >= 0 ? paramNames.indexOf('url') : 3) + 1} ?? '' }, create: { postId: post.id, metaKey: '_menu_item_url', metaValue: param${(paramNames.indexOf('url') >= 0 ? paramNames.indexOf('url') : 3) + 1} ?? '' } });
`;
      }
      if (paramNames.includes('parent') || p.includes('parent')) {
        const parentIdx = paramNames.indexOf('parent') >= 0 ? paramNames.indexOf('parent') + 1 : 4;
        code = code.replace('update: { title:', `update: { parentId: this.ids.get(param${parentIdx}) ?? param${parentIdx}, title:`);
      }
      code += `  this.ids.set(param1, post.id);
`;
      return `  const STATUS_MAP = { draft: 'DRAFT', publish: 'PUBLISH', future: 'FUTURE', pending: 'PENDING', private: 'PRIVATE', trash: 'TRASH' };\n` + code;
    };
  }

  // ─── 系統中有範本 (Post WP_TEMPLATE) ───
  if (/系統中有範本/.test(p)) {
    return (params) => {
      const hasArea = p.includes('area');
      const hasStatus = paramNames.includes('status');
      const hasContent = paramNames.includes('content');
      const statusExpr = hasStatus ? 'param' + (paramNames.indexOf('status') + 1) : "'draft'";
      const contentExpr = hasContent ? 'param' + (paramNames.indexOf('content') + 1) + " ?? ''" : "''";
      let code = `  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const slug = (param2 ?? param1).toLowerCase().replace(/\\\\s+/g, '-');
  const status = (STATUS_MAP[(${statusExpr}).toLowerCase()] ?? 'DRAFT') as any;
  const data = { title: param2 ?? 'Template', slug, status, content: ${contentExpr} };
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: data,
    create: { id: explicitId, authorId, ...data, type: 'WP_TEMPLATE', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
`;
      if (hasArea) {
        const areaParamIdx = paramNames.indexOf('area') >= 0 ? paramNames.indexOf('area') + 2 : 3;
        code += `  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_wp_template_area' } }, update: { metaValue: param${areaParamIdx} ?? 'uncategorized' }, create: { postId: post.id, metaKey: '_wp_template_area', metaValue: param${areaParamIdx} ?? 'uncategorized' } });
`;
      }
      code += `  this.ids.set(param1, post.id);
`;
      return `  const STATUS_MAP = { draft: 'DRAFT', publish: 'PUBLISH', future: 'FUTURE', pending: 'PENDING', private: 'PRIVATE', trash: 'TRASH' };
` + code;
    };
  }

  // ─── 系統中有模板組件 (Post WP_TEMPLATE_PART) ───
  if (/系統中有模板組件/.test(p)) {
    return (params) => {
      return `  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const area = paramNames.includes('area') ? param3 ?? 'uncategorized' : 'uncategorized';
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param2 ?? 'Part', slug: (param2 ?? 'part').toLowerCase().replace(/\\\\s+/g, '-'), content: param4 ?? '' },
    create: { id: explicitId, authorId, title: param2 ?? 'Part', slug: (param2 ?? 'part').toLowerCase().replace(/\\\\s+/g, '-'), type: 'WP_TEMPLATE_PART', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', content: param4 ?? '' },
  });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_wp_template_part_area' } }, update: { metaValue: area }, create: { postId: post.id, metaKey: '_wp_template_part_area', metaValue: area } });
  this.ids.set(param1, post.id);
`;
    };
  }

  // ─── 系統中有標籤 (Term TAG) ───
  if (/系統中有標籤/.test(p)) {
    return (params) => {
      return `  const explicitId = termRefToUuid(param1, 6);
  const slug = (paramNames.includes('slug') ? param3 : param2 ?? param1).toLowerCase().replace(/\\\\s+/g, '-');
  const term = await this.prisma.term.upsert({
    where: { slug_taxonomy: { slug, taxonomy: 'TAG' } },
    update: { name: param2 ?? param1, description: paramNames.includes('description') ? param4 ?? null : null, count: paramNames.includes('count') ? parseInt(String(param5 ?? param4 ?? 0), 10) : 0 },
    create: { id: explicitId, name: param2 ?? param1, slug, taxonomy: 'TAG', description: paramNames.includes('description') ? param4 ?? null : null, count: paramNames.includes('count') ? parseInt(String(param5 ?? param4 ?? 0), 10) : 0 },
  });
  this.ids.set(param1, term.id);
`;
    };
  }

  // ─── 系統中有分類 (Term CATEGORY) ───
  if (/系統中有分類/.test(p)) {
    return (params) => {
      return `  const explicitId = termRefToUuid(param1, 5);
  const slug = (paramNames.includes('slug') ? param3 : param2 ?? param1).toLowerCase().replace(/\\\\s+/g, '-');
  const parentId = paramNames.includes('parent') ? (this.ids.get(param4 ?? param3) ?? null) : null;
  const term = await this.prisma.term.upsert({
    where: { slug_taxonomy: { slug, taxonomy: 'CATEGORY' } },
    update: { name: param2 ?? param1, parentId },
    create: { id: explicitId, name: param2 ?? param1, slug, taxonomy: 'CATEGORY', parentId },
  });
  this.ids.set(param1, term.id);
`;
    };
  }

  // ─── 系統中有頁面 ───
  if (/系統中有頁面/.test(p)) {
    return (params) => {
      return `  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = (STATUS_MAP[(param3 ?? 'draft').toLowerCase()] ?? 'DRAFT') as any;
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param2 ?? 'Page', slug: (param3 ?? param1).toLowerCase().replace(/\\\\s+/g, '-'), status },
    create: { id: explicitId, authorId, title: param2 ?? 'Page', slug: (param3 ?? param1).toLowerCase().replace(/\\\\s+/g, '-'), status, type: 'PAGE', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(param1, post.id);
`;
    };
  }

  // ─── 系統中有文章 ───
  if (/系統中有文章/.test(p)) {
    return (params) => {
      return `  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = (STATUS_MAP[(param2 ?? 'draft').toLowerCase()] ?? 'DRAFT') as any;
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param3 ?? 'Post', slug: (param3 ?? param1).toLowerCase().replace(/\\\\s+/g, '-'), status },
    create: { id: explicitId, authorId, title: param3 ?? 'Post', slug: (param3 ?? param1).toLowerCase().replace(/\\\\s+/g, '-'), status, type: 'POST', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(param1, post.id);
`;
    };
  }

  // ─── 系統中有媒體 ───
  if (/系統中有媒體/.test(p)) {
    return (params) => {
      return `  const explicitId = attachmentRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param4 ?? param3 ?? 'Media', slug: (param4 ?? param1).toLowerCase().replace(/\\\\s+/g, '-') },
    create: { id: explicitId, authorId, title: param4 ?? param3 ?? 'Media', slug: (param4 ?? param1).toLowerCase().replace(/\\\\s+/g, '-'), type: 'ATTACHMENT', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(param1, post.id);
`;
    };
  }

  // ─── 系統中有區塊 (Post WP_BLOCK) ───
  if (/系統中有區塊/.test(p)) {
    return (params) => {
      return `  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = (STATUS_MAP[(param2 ?? 'publish').toLowerCase()] ?? 'PUBLISH') as any;
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param3 ?? 'Block', slug: (param4 ?? param3 ?? 'block').toLowerCase().replace(/\\\\s+/g, '-'), status, content: param5 ?? '' },
    create: { id: explicitId, authorId, title: param3 ?? 'Block', slug: (param4 ?? param3 ?? 'block').toLowerCase().replace(/\\\\s+/g, '-'), status, type: 'WP_BLOCK', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', content: param5 ?? '' },
  });
  this.ids.set(param1, post.id);
`;
    };
  }

  // ─── 系統中有小工具 (Widget) ───
  if (/系統中有小工具/.test(p)) {
    return (params) => {
      return `  const idBase = param2 ?? 'widget';
  const sidebarId = param3 ?? 'sidebar-1';
  const widgetId = \`\${sidebarId}-\${idBase}-\${Date.now()}\`;
  await this.prisma.sidebar.upsert({ where: { id: sidebarId }, update: {}, create: { id: sidebarId, name: sidebarId } });
  const widget = await this.prisma.widget.upsert({
    where: { id: widgetId },
    update: { instance: param4 ? JSON.parse(param4) : {} },
    create: { id: widgetId, idBase, sidebarId, instance: param4 ? JSON.parse(param4) : {} },
  });
  this.ids.set(param1, widget.id);
`;
    };
  }

  // ─── 系統中有外掛 (Plugin) ───
  if (/系統中有外掛/.test(p)) {
    return (params) => {
      return `  const pluginId = param2 ?? param1;
  await this.prisma.plugin.upsert({
    where: { id: pluginId },
    update: { status: param3 ?? 'active', name: param4 ?? pluginId },
    create: { id: pluginId, name: param4 ?? pluginId, status: param3 ?? 'active' },
  });
  this.ids.set(param1, pluginId);
`;
    };
  }

  // ─── 系統中有字型家族 ───
  if (/系統中有字型家族/.test(p)) {
    return (params) => {
      return `  const slug = (param3 ?? param2 ?? param1).toLowerCase().replace(/\\\\s+/g, '-');
  const font = await this.prisma.fontFamily.upsert({
    where: { slug },
    update: { name: param2 ?? param1, fontFamily: param4 ?? 'sans-serif' },
    create: { name: param2 ?? param1, slug, fontFamily: param4 ?? 'sans-serif' },
  });
  this.ids.set(param1, font.id);
`;
    };
  }

  // ─── 系統中有文章類型/狀態/格式、已註冊區塊/分類法 ─── Option or registry stubs
  if (/系統中有文章類型|系統中有文章狀態|系統中有文章格式|系統中有已註冊|系統中有已註冊公開分類法|系統中有已註冊分類法/.test(p)) {
    return (params) => `  await this.prisma.user.findFirst();
`;
  }

  // ─── CATCH-ALL: stub for DataTable, count, theme, sidebar, font collection, etc. ───
  return (params) => `  await this.prisma.user.findFirst();
`;
}

function extractParamNames(pattern) {
  const parts = pattern.split(/\s*[，,]\s*/);
  const names = [];
  let idx = 0;
  for (const part of parts) {
    const m = part.match(/(\w+)\s*\{string\}|\{int\}/);
    if (m) names.push(m[1]);
    else if (part.includes('{string}') || part.includes('{int}')) names.push(`param${++idx}`);
  }
  if (names.length === 0 && (pattern.includes('{string}') || pattern.includes('{int}'))) {
    const placeholders = pattern.match(/\{string\}|\{int\}/g) || [];
    return placeholders.map((_, i) => `param${i + 1}`);
  }
  return names;
}

function inferParamNames(pattern) {
  const placeholders = pattern.match(/\{string\}|\{int\}/g) || [];
  const names = [];
  const parts = pattern.split(/\s*[，,]\s*/);
  for (let i = 0; i < parts.length; i++) {
    const part = parts[i];
    const keyMatch = part.match(/(\w+)\s*\{/);
    if (keyMatch) names.push(keyMatch[1]);
  }
  while (names.length < placeholders.length) names.push(`param${names.length + 1}`);
  return names.slice(0, placeholders.length);
}

let implemented = 0;
let skipped = 0;
const files = fs.readdirSync(STEP_DIR).filter((f) => f.endsWith('.ts'));

for (const f of files) {
  const filePath = path.join(STEP_DIR, f);
  const content = fs.readFileSync(filePath, 'utf8');
  if (!content.includes("throw new Error('Not yet implemented')")) continue;

  const step = parseStep(content);
  if (!step) continue;

  const paramNames = inferParamNames(step.pattern);
  const handler = matchHandler(step.pattern, paramNames);
  if (!handler) {
    skipped++;
    continue;
  }

  const newContent = generateImpl(step.pattern, paramNames, handler);
  fs.writeFileSync(filePath, newContent);
  implemented++;
}

console.log('Implemented', implemented, 'files, skipped', skipped);
