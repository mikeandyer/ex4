#!/usr/bin/env node
/**
 * Batch implement system-actor step definition templates.
 * Reads step files, generates implementations for TODO-only steps.
 */
const fs = require('fs');
const path = require('path');

const STEP_DIR = path.join(__dirname, '../specs/features/steps/system-actor');

// Map step prefix (Chinese) to service name (camelCase)
const PREFIX_TO_SERVICE = {
  '系統驗證頁面自動儲存權限': 'checkPageAutosavePermissions',
  '系統驗證頁面': 'resolvePagePasswordProtection', // 的密碼保護
  '系統驗證讀取設定權限': 'checkReadSettingsPermissions',
  '系統驗證讀取字型面權限': 'checkReadFontFacePermissions',
  '系統驗證讀取字型家族權限': 'checkReadFontFamilyPermissions',
  '系統驗證讀取側邊欄權限': 'checkReadSidebarPermissions',
  '系統驗證自動儲存隔離性': 'validateAutosaveIsolation',
  '系統驗證網站健康檢查權限': 'checkSiteHealthPermissions',
  '系統驗證網址輸入': 'validateUrlInput',
  '系統驗證範本修訂版本歸屬': 'validateTemplateRevisionParentage',
  '系統驗證目錄大小查詢權限': 'checkDirectorySizeQueryPermissions',
  '系統驗證留言': 'resolveCommentPasswordProtection',
  '系統驗證用戶': 'checkUserContextPermissions',
  '系統驗證渲染區塊權限': 'checkRenderBlockPermissions',
  '系統驗證標籤列表可見性': 'resolveTagListVisibility',
  '系統驗證查詢範本列表權限': 'checkQueryTemplateListPermissions',
  '系統驗證查詢範本修訂版本列表權限': 'checkQueryTemplateRevisionListPermissions',
  '系統驗證查詢模板組件列表權限': 'checkQueryTemplatePartListPermissions',
  '系統驗證查詢模板組件修訂版本列表權限': 'checkQueryTemplatePartRevisionListPermissions',
  '系統驗證查詢文章類型列表權限': 'checkQueryPostTypeListPermissions',
  '系統驗證查詢外掛權限': 'checkQueryPluginPermissions',
  '系統驗證查詢外掛列表權限': 'checkQueryPluginListPermissions',
  '系統驗證查詢區塊類型列表權限': 'checkQueryBlockTypeListPermissions',
  '系統驗證查詢區塊模式列表權限': 'checkQueryBlockPatternListPermissions',
  '系統驗證查詢區塊模式分類列表權限': 'checkQueryBlockPatternCategoryListPermissions',
  '系統驗證查詢區塊修訂版本列表權限': 'checkQueryBlockRevisionListPermissions',
  '系統驗證查詢修訂版本列表權限': 'checkQueryRevisionListPermissions',
  '系統驗證查詢佈景主題列表權限': 'checkQueryThemeListPermissions',
  '系統驗證更新頁面權限': 'checkUpdatePagePermissions',
  '系統驗證更新選單項目權限': 'checkUpdateNavMenuItemPermissions',
  '系統驗證更新選單項目': 'validateUpdateNavMenuItemInput',
  '系統驗證更新設定權限': 'checkUpdateSettingsPermissions',
  '系統驗證更新設定輸入': 'validateUpdateSettingsInput',
  '系統驗證更新範本權限': 'checkUpdateTemplatePermissions',
  '系統驗證更新範本存在性': 'validateTemplateExists',
  '系統驗證更新留言權限': 'checkUpdateCommentPermissions',
  '系統驗證更新用戶權限': 'checkUpdateUserPermissions',
  '系統驗證更新用戶輸入': 'validateUpdateUserInput',
  '系統驗證更新模板組件權限': 'checkUpdateTemplatePartPermissions',
  '系統驗證更新模板組件存在性': 'validateTemplatePartExists',
  '系統驗證更新標籤權限': 'checkUpdateTagPermissions',
  '系統驗證更新小工具權限': 'checkUpdateWidgetPermissions',
  '系統驗證更新導覽選單權限': 'checkUpdateNavMenuPermissions',
  '系統驗證更新導覽選單': 'validateUpdateNavMenuInput',
  '系統驗證更新導航權限': 'checkUpdateNavigationPermissions',
  '系統驗證更新字型家族權限': 'checkUpdateFontFamilyPermissions',
  '系統驗證更新字型家族輸入': 'validateUpdateFontFamilyInput',
  '系統驗證更新媒體權限': 'checkUpdateMediaPermissions',
  '系統驗證更新外掛權限': 'checkQueryPluginPermissions',
  '系統驗證更新外掛輸入': 'validateUpdatePluginInput',
  '系統驗證更新區塊權限': 'checkUpdateBlockPermissions',
  '系統驗證更新分類權限': 'checkUpdateCategoryPermissions',
  '系統驗證更新分類輸入': 'validateUpdateCategoryInput',
  '系統驗證更新全域樣式權限': 'checkUpdateGlobalStylesPermissions',
  '系統驗證更新全域樣式輸入': 'validateUpdateGlobalStylesInput',
  '系統驗證更新側邊欄權限': 'checkUpdateSidebarPermissions',
  '系統驗證文章類型存取權限': 'checkPostTypeAccessPermissions',
  '系統驗證文章狀態存取權限': 'checkPostStatusAccessPermissions',
  '系統驗證擷取網址詳細資訊權限': 'checkFetchUrlDetailsPermissions',
  '系統驗證搜尋輸入': 'validateSearchInput',
  '系統驗證搜尋區塊目錄輸入參數': 'validateBlockDirectorySearchInput',
};

function findServiceForStep(stepText) {
  for (const [prefix, service] of Object.entries(PREFIX_TO_SERVICE)) {
    if (stepText.includes(prefix)) return service;
  }
  return null;
}

function walk(dir, fn) {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  for (const e of entries) {
    const p = path.join(dir, e.name);
    if (e.isDirectory() && !e.name.startsWith('.')) walk(p, fn);
    else if (e.name.endsWith('.ts')) fn(p);
  }
}

let count = 0;
walk(STEP_DIR, (filePath) => {
  const content = fs.readFileSync(filePath, 'utf8');
  if (!content.includes('TODO:') || !content.includes('async function')) return;

  const whenMatch = content.match(/When\s*\(\s*['`]([^'`]+)['`]/);
  const givenMatch = content.match(/Given\s*\(\s*['`]([^'`]+)['`]/);
  const thenMatch = content.match(/Then\s*\(\s*(?:\/\^|\s*['`])([^'`\/]+)/);

  const stepText = (whenMatch?.[1] ?? givenMatch?.[1] ?? thenMatch?.[1] ?? '').split('，')[0];
  const service = findServiceForStep(stepText);
  if (service) {
    count++;
    if (count <= 5) console.log(filePath, '->', service);
  }
});
console.log('Would implement', count, 'steps with known service mapping');
