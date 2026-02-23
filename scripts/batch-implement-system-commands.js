#!/usr/bin/env node
/**
 * Batch implement system-command step definitions.
 * Each step calls this.services.<serviceName>.execute(cmd).
 * Uses COMMAND_PREFIX_TO_SERVICE to map step patterns to services.
 */
const fs = require('fs');
const path = require('path');

const STEP_DIR = path.join(__dirname, '../specs/features/steps/system-actor/system-commands');

const COMMAND_PREFIX_TO_SERVICE = {
  '系統建立區塊記錄': 'insertBlockRecord',
  '系統建立選單項目記錄': 'insertNavMenuItemRecord',
  '系統建立留言記錄': 'insertCommentRecord',
  '系統建立導覽選單記錄': 'insertNavMenuRecord',
  '系統建立導航記錄': 'insertNavigationRecord',
  '系統建立分類記錄': 'insertCategoryRecord',
  '系統建立頁面記錄': 'insertPageRecord',
  '系統建立範本記錄': 'insertTemplateRecord',
  '系統建立模板組件記錄': 'insertTemplatePartRecord',
  '系統建立標籤記錄': 'insertTagRecord',
  '系統對範本建立記錄': 'insertTemplateRecord',
  '系統對模板組件建立記錄': 'insertTemplatePartRecord',
  '系統對標籤建立記錄': 'insertTagRecord',
  '系統永久刪除區塊': 'forceDeleteBlock',
  '系統永久刪除區塊修訂版本': 'forceDeleteBlockRevision',
  '系統永久刪除頁面修訂版本': 'forceDeletePageRevision',
  '系統永久刪除選單項目修訂版本': 'forceDeleteNavMenuItemRevision',
  '系統永久刪除選單項目': 'forceDeleteNavMenuItem',
  '系統永久刪除範本修訂版本': 'forceDeleteTemplateRevision',
  '系統永久刪除範本': 'forceDeleteTemplate',
  '系統永久刪除留言': 'forceDeleteComment',
  '系統永久刪除用戶': 'forceDeleteUser',
  '系統永久刪除模板組件修訂版本': 'forceDeleteTemplatePartRevision',
  '系統永久刪除模板組件': 'forceDeleteTemplatePart',
  '系統永久刪除標籤': 'forceDeleteTag',
  '系統永久刪除小工具': 'forceDeleteWidget',
  '系統永久刪除導覽選單': 'forceDeleteNavMenu',
  '系統永久刪除導航修訂版本': 'forceDeleteNavigationRevision',
  '系統永久刪除導航': 'forceDeleteNavigation',
  '系統永久刪除分類': 'forceDeleteCategory',
  '系統還原導航': 'restoreNavigation',
  '系統讀取所有設定': 'readAllSettings',
  '系統設定頁面': 'setPageRelatedData',
  '系統計算各目錄磁碟使用量': 'calculateDirectorySizes',
  '系統為頁面生成唯一 slug': 'generatePageUniqueSlug',
  '系統為頁面建立自動儲存': 'createPageAutosave',
  '系統為選單項目建立自動儲存': 'createNavMenuItemAutosave',
  '系統為標籤生成唯一 slug': 'generateTagUniqueSlug',
  '系統為文章建立自動儲存': 'createPostAutosave',
  '系統為導覽選單指派位置': 'assignNavMenuLocations',
  '系統為導航建立自動儲存': 'createNavigationAutosave',
  '系統為媒體產生中繼資料': 'generateMediaMetadata',
  '系統為媒體生成唯一 slug': 'generateMediaUniqueSlug',
  '系統為區塊生成唯一 slug': 'generateBlockUniqueSlug',
  '系統為區塊建立自動儲存': 'createBlockAutosave',
  '系統為分類生成唯一 slug': 'generateCategoryUniqueSlug',
  '系統決定用戶列表可見範圍': 'resolveUserListVisibility',
  '系統決定媒體列表可見範圍': 'resolveMediaListVisibility',
  '系統更新標籤': 'updateTag',
  '系統更新文章': 'updatePost',
  '系統更新導覽選單': 'updateNavMenuLocations',
  '系統更新媒體': 'updateMedia',
  '系統更新區塊': 'updateBlock',
  '系統推導側邊欄': 'deriveSidebarStatus',
  '系統從套件庫安裝外掛': 'installPluginFromDirectory',
  '系統對選單項目執行部分更新': 'patchNavMenuItem',
  '系統對網站設定執行部分更新': 'patchSiteSettings',
  '系統對範本執行更新': 'updateTemplate',
  '系統對 Media 建立記錄': 'insertMediaRecord',
  '系統對 Media': 'updateMedia',
  '系統將範本': 'trashTemplate',
  '系統將模板組件': 'trashTemplatePart',
  '系統對留言移至回收桶': 'trashComment',
  '系統對區塊移至回收桶': 'trashBlock',
  '系統對留言執行部分更新': 'patchComment',
  '系統對用戶執行建立': 'createUser',
  '系統對用戶執行更新': 'updateUser',
  '系統對模板組件執行更新': 'updateTemplatePart',
  '系統對範本建立記錄': 'insertTemplateRecord',
  '系統執行 dotorg 通訊健康檢查': 'executeDotorgCommunicationTest',
  '系統執行背景更新健康檢查': 'executeBackgroundUpdatesTest',
  // Additional mappings for executeCommand fallback (services we implemented)
  '系統匯出區塊模板': 'exportSiteTemplates',
  '系統對小工具執行建立': 'createWidget',
  '系統對小工具執行更新': 'updateWidget',
  '系統對小工具': 'updateWidget',
  '系統對側邊欄更新': 'updateSidebarWidgets',
  '系統對側邊欄': 'updateSidebarWidgets',
};

// Fallback: map pattern start to generic service (for any remaining)
function getFallbackService(stepText) {
  const n = stepText.replace(/\s*\{[^}]+\}\s*/g, ' ').replace(/\s+/g, '');
  if (n.includes('系統')) return 'executeCommand';
  return null;
}

function findServiceForStep(stepText) {
  const normalized = stepText.replace(/\s*\{[^}]+\}\s*/g, ' ').replace(/\s+/g, ' ').trim();
  const normalizedNoSpaces = normalized.replace(/\s+/g, '');
  const prefixes = Object.keys(COMMAND_PREFIX_TO_SERVICE).sort((a, b) => b.length - a.length);
  for (const prefix of prefixes) {
    const prefixNoSpaces = prefix.replace(/\s+/g, '');
    if (normalizedNoSpaces.includes(prefixNoSpaces) || normalizedNoSpaces.startsWith(prefixNoSpaces)) {
      return COMMAND_PREFIX_TO_SERVICE[prefix];
    }
  }
  return null;
}

function parseStepPattern(content) {
  const whenMatch = content.match(/When\s*\(\s*['`]([^'`]+)['`]/);
  if (!whenMatch) return null;
  const fullPattern = whenMatch[1];
  const paramMatches = fullPattern.matchAll(/(\w+)\s*\{[^}]+\}/g);
  let params = [...paramMatches].map((m) => m[1]);
  const placeholders = fullPattern.match(/\{[^}]+\}/g) || [];
  let paramTypes = placeholders.map((p) => (p === '{int}' ? 'number' : 'string'));
  const hasDataTable = content.includes('DataTable') || content.includes('table:');
  if (hasDataTable) {
    params = [...params, 'table'];
    paramTypes = [...paramTypes, 'DataTable'];
  }
  return { fullPattern, params, paramTypes, hasDataTable };
}

function generateImpl(service, stepInfo, content) {
  const { fullPattern, params, paramTypes } = stepInfo;
  const paramNames = params.map((_, i) => (params[i] === 'table' ? 'table' : `param${i + 1}`));
  const funcParams = params.map((p, i) => (p === 'table' ? 'table: DataTable' : `param${i + 1}: ${paramTypes[i] || 'string'}`)).join(', ');
  const paramList = params.length ? `, ${paramNames.join(', ')}` : '';

  const idParams = ['requesterId', 'requester_id', 'pageId', 'postId', 'commentId', 'blockId', 'templateId', 'template_part_id', 'sidebar_id', 'context', 'parentId', 'parent_id', 'object_id', 'menus', 'post', 'parent', 'object', 'navigationId', 'parentBlockId', 'revisionId', 'reassign', 'page', 'template', 'template_part', 'nav_menu_item', 'category', 'tag', 'nav_menu', 'navigation', 'media', 'widget', 'user', 'plugin', 'font_family', 'font_face'];

  let body = `    const service = this.services.${service} as { execute(cmd: unknown): Promise<unknown> };\n`;
  body += `    const cmd: Record<string, unknown> = {};\n`;
  params.forEach((p, i) => {
    const idx = i + 1;
    if (p === 'table') {
      body += `    cmd['table'] = table;\n`;
    } else if (idParams.includes(p) || ['pageId', 'page', '頁面'].includes(p)) {
      body += `    cmd['${p}'] = param${idx} != null && param${idx} !== '' ? (this.ids.get(String(param${idx})) ?? param${idx}) : (param${idx} ?? null);\n`;
    } else {
      body += `    cmd['${p}'] = param${idx};\n`;
    }
  });
  body += `    try {\n`;
  body += `      const result = await service.execute(cmd);\n`;
  body += `      this.lastResult = result;\n`;
  body += `      this.lastError = null;\n`;
  body += `    } catch (error) {\n`;
  body += `      if (error instanceof Error && error.message === 'Not yet implemented') {\n`;
  body += `        throw error;\n`;
  body += `      }\n`;
  body += `      this.lastError = error instanceof Error ? error : new Error(String(error));\n`;
  body += `      this.lastResult = null;\n`;
  body += `    }\n`;

  let imports = `import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
`;
  if (fullPattern.includes('meta:') || content.includes('DataTable')) {
    imports = `import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
`;
  }

  return `${imports}

When(
  '${fullPattern}',
  async function (this: CustomWorld${paramList}) {
${body}  },
);
`;
}

let implemented = 0;
let skipped = 0;
let migrated = 0;
const skippedPrefixes = new Set();
const files = fs.readdirSync(STEP_DIR);

for (const f of files) {
  if (!f.endsWith('.ts')) continue;
  const filePath = path.join(STEP_DIR, f);
  let content = fs.readFileSync(filePath, 'utf8');

  const stepInfo = parseStepPattern(content);
  if (!stepInfo) continue;

  let service = findServiceForStep(stepInfo.fullPattern);
  if (!service) {
    service = getFallbackService(stepInfo.fullPattern);
  }
  if (!service) {
    if (content.includes("throw new Error('Not yet implemented')")) {
      skipped++;
      const prefix = stepInfo.fullPattern.split('，')[0].split('，')[0];
      skippedPrefixes.add(prefix);
    }
    continue;
  }

  // Migrate executeCommand to specific service when we have a better mapping
  if (content.includes('executeCommand') && service !== 'executeCommand') {
    content = content.replace(
      /this\.services\.executeCommand/g,
      `this.services.${service}`,
    );
    fs.writeFileSync(filePath, content);
    migrated++;
  } else if (content.includes("throw new Error('Not yet implemented')")) {
    const newContent = generateImpl(service, stepInfo, content);
    fs.writeFileSync(filePath, newContent);
    implemented++;
  }
}

console.log('System-commands: implemented', implemented, 'migrated from executeCommand', migrated, 'skipped', skipped);
if (skippedPrefixes.size > 0 && skippedPrefixes.size <= 30) {
  console.log('Skipped prefixes:', [...skippedPrefixes].slice(0, 30));
}
