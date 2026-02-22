#!/usr/bin/env node
/**
 * Batch implement system-query step definitions.
 * Uses PREFIX_TO_SERVICE to map step patterns to services.
 * Processes files with throw new Error('Not yet implemented') in body.
 */
const fs = require('fs');
const path = require('path');

const STEP_DIR = path.join(__dirname, '../specs/features/steps/system-actor/system-queries');

const PREFIX_TO_SERVICE = {
  // Existing
  '系統驗證頁面自動儲存權限': 'checkPageAutosavePermissions',
  '系統驗證頁面': 'resolvePagePasswordProtection',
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
  '系統驗證更新外掛輸入': 'validateUpdatePluginInput',
  '系統驗證更新外掛權限': 'checkUpdatePluginPermissions',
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
  '系統驗證搜尋區塊目錄權限': 'checkSearchBlockDirectoryPermissions',
  '系統驗證搜尋佈景模式目錄權限': 'checkSearchPatternDirectoryPermissions',
  // Create - pages, blocks, comments, users, etc.
  '系統驗證建立頁面輸入': 'validateCreatePageInput',
  '系統驗證建立選單項目輸入': 'validateCreateNavMenuItemInput',
  '系統驗證建立選單項目自動儲存權限': 'checkCreateNavMenuItemAutosavePermissions',
  '系統驗證建立選單項目權限': 'checkCreateNavMenuItemPermissions',
  '系統驗證建立自動儲存權限': 'checkCreateAutosavePermissions',
  '系統驗證建立範本輸入': 'validateCreateTemplateInput',
  '系統驗證建立範本權限': 'checkCreateTemplatePermissions',
  '系統驗證建立留言輸入': 'validateCreateCommentInput',
  '系統驗證建立留言權限': 'checkCreateCommentPermissions',
  '系統驗證建立用戶輸入': 'validateCreateUserInput',
  '系統驗證建立用戶權限': 'checkCreateUserPermissions',
  '系統驗證建立模板組件輸入': 'validateCreateTemplatePartInput',
  '系統驗證建立模板組件權限': 'checkCreateTemplatePartPermissions',
  '系統驗證建立標籤輸入': 'validateCreateTagInput',
  '系統驗證建立標籤權限': 'checkCreateTagPermissions',
  '系統驗證建立小工具輸入': 'validateCreateWidgetInput',
  '系統驗證建立小工具權限': 'checkCreateWidgetPermissions',
  '系統驗證建立導覽選單輸入': 'validateCreateNavMenuInput',
  '系統驗證建立導覽選單權限': 'checkCreateNavMenuPermissions',
  '系統驗證建立導航輸入': 'validateCreateNavigationInput',
  '系統驗證建立導航權限': 'checkCreateNavigationPermissions',
  '系統驗證建立字型面輸入': 'validateCreateFontFaceInput',
  '系統驗證建立字型面權限': 'checkCreateFontFacePermissions',
  '系統驗證建立字型家族輸入': 'validateCreateFontFamilyInput',
  '系統驗證建立字型家族權限': 'checkCreateFontFamilyPermissions',
  '系統驗證建立區塊輸入': 'validateCreateBlockInput',
  '系統驗證建立區塊自動儲存權限': 'checkCreateBlockAutosavePermissions',
  '系統驗證建立區塊權限': 'checkCreateBlockPermissions',
  '系統驗證建立分類輸入': 'validateCreateCategoryInput',
  '系統驗證建立分類權限': 'checkCreateCategoryPermissions',
  '系統驗證導航自動儲存權限': 'checkNavigationAutosavePermissions',
  '系統驗證安裝外掛輸入': 'validateInstallPluginInput',
  '系統驗證安裝外掛權限': 'checkInstallPluginPermissions',
  // Get/Fetch permissions
  '系統驗證取得頁面修訂版本權限': 'checkGetPageRevisionPermissions',
  '系統驗證取得選單項目權限': 'checkGetNavMenuItemPermissions',
  '系統驗證取得選單項目修訂版本權限': 'checkGetNavMenuItemRevisionPermissions',
  '系統驗證取得選單位置權限': 'checkGetMenuLocationPermissions',
  '系統驗證取得範本權限': 'checkGetTemplatePermissions',
  '系統驗證取得範本修訂版本權限': 'checkGetTemplateRevisionPermissions',
  '系統驗證取得模板組件權限': 'checkGetTemplatePartPermissions',
  '系統驗證取得模板組件修訂版本權限': 'checkGetTemplatePartRevisionPermissions',
  '系統驗證取得小工具類型權限': 'checkGetWidgetTypePermissions',
  '系統驗證取得小工具權限': 'checkGetWidgetPermissions',
  '系統驗證取得導覽選單權限': 'checkGetNavMenuPermissions',
  '系統驗證取得導航修訂版本權限': 'checkGetNavigationRevisionPermissions',
  '系統驗證取得區塊類型權限': 'checkGetBlockTypePermissions',
  '系統驗證取得區塊修訂版本權限': 'checkGetBlockRevisionPermissions',
  // Delete permissions
  '系統驗證刪除修訂版本權限': 'checkDeleteRevisionPermissions',
  '系統驗證刪除修訂版本的 force 參數': 'validateDeleteRevisionForceParam',
  '系統驗證刪除修訂版本輸入': 'validateDeleteRevisionInput',
  '系統驗證刪除分類權限': 'checkDeleteCategoryPermissions',
  '系統驗證刪除區塊修訂版本權限': 'checkDeleteBlockRevisionPermissions',
  '系統驗證刪除外掛權限': 'checkDeletePluginPermissions',
  '系統驗證刪除媒體權限': 'checkDeleteMediaPermissions',
  '系統驗證刪除字型家族權限': 'checkDeleteFontFamilyPermissions',
  '系統驗證刪除字型面權限': 'checkDeleteFontFacePermissions',
  '系統驗證刪除導航修訂版本權限': 'checkDeleteNavigationRevisionPermissions',
  '系統驗證刪除導覽選單權限': 'checkDeleteNavMenuPermissions',
  '系統驗證刪除導覽選單的 force 參數': 'validateDeleteNavMenuForceParam',
  '系統驗證刪除標籤權限': 'checkDeleteTagPermissions',
  '系統驗證刪除模板組件修訂版本權限': 'checkDeleteTemplatePartRevisionPermissions',
  '系統驗證刪除模板組件權限': 'checkDeleteTemplatePartPermissions',
  '系統驗證刪除用戶權限': 'checkDeleteUserPermissions',
  '系統驗證刪除範本修訂版本權限': 'checkDeleteTemplateRevisionPermissions',
  '系統驗證刪除範本修訂版本輸入': 'validateDeleteTemplateRevisionInput',
  '系統驗證刪除範本權限': 'checkDeleteTemplatePermissions',
  '系統驗證刪除選單項目修訂版本權限': 'checkDeleteNavMenuItemRevisionPermissions',
  '系統驗證刪除選單項目權限': 'checkDeleteNavMenuItemPermissions',
  '系統驗證刪除選單項目的 force 參數': 'validateDeleteNavMenuItemForceParam',
  '系統驗證刪除頁面修訂版本權限': 'checkDeletePageRevisionPermissions',
  // Block/Password/Resolve
  '系統驗證區塊': 'resolveBlockPasswordProtection',
  '系統驗證區塊可渲染性': 'checkBlockRenderability',
  // List permissions
  '系統驗證取得佈景主題權限': 'checkGetThemePermissions',
  '系統驗證取得修訂版本權限': 'checkGetRevisionPermissions',
  '系統驗證取得備用導覽選單權限': 'checkGetFallbackNavMenuPermissions',
  '系統驗證取得全域樣式修訂版本權限': 'checkGetGlobalStylesRevisionPermissions',
  '系統驗證取得全域樣式權限': 'checkGetGlobalStylesPermissions',
  '系統驗證列出側邊欄權限': 'checkListSidebarPermissions',
  '系統驗證列出全域樣式修訂版本權限': 'checkListGlobalStylesRevisionPermissions',
  '系統驗證列出分類權限': 'checkListCategoryPermissions',
  '系統驗證列出字型家族權限': 'checkListFontFamilyPermissions',
  '系統驗證列出字型面權限': 'checkListFontFacePermissions',
  '系統驗證列出小工具權限': 'checkListWidgetPermissions',
  '系統驗證列出小工具類型權限': 'checkListWidgetTypePermissions',
  '系統驗證列出留言權限': 'checkListCommentPermissions',
  '系統驗證列表導航修訂版本權限': 'checkListNavigationRevisionPermissions',
  '系統驗證列表導覽選單權限': 'checkListNavMenuPermissions',
  '系統驗證列表選單位置權限': 'checkListMenuLocationPermissions',
  '系統驗證列表選單項目修訂版本權限': 'checkListNavMenuItemRevisionPermissions',
  '系統驗證列表選單項目權限': 'checkListNavMenuItemPermissions',
  '系統驗證列表頁面修訂版本權限': 'checkListPageRevisionPermissions',
  // Upload/Other
  '系統驗證上傳媒體權限': 'checkUploadMediaPermissions',
  '系統驗證上傳媒體輸入': 'validateUploadMediaInput',
  '系統驗證修訂版本歸屬': 'validateRevisionParentage',
  '系統驗證分類法列表可見性': 'resolveTaxonomyListVisibility',
  '系統驗證 dotorg 通訊測試權限': 'checkDotorgCommunicationTestPermissions',
};

// Non-系統驗證 prefixes - query pipeline steps (stub services)
const QUERY_PREFIX_TO_SERVICE = {
  '系統以': 'filterResponseByContext',
  '系統依 context': 'filterByContext',
  '系統取得側邊欄': 'getSidebar',
  '系統取得分類法': 'getTaxonomy',
  '系統取得小工具': 'getWidget',
  '系統取得所有側邊欄': 'getAllSidebars',
  '系統取得所有小工具': 'getAllWidgets',
  '系統取得所有小工具類型': 'getAllWidgetTypes',
  '系統取得所有已註冊的區塊模式': 'getAllBlockPatterns',
  '系統取得所有已註冊的區塊模式分類': 'getAllBlockPatternCategories',
  '系統套用媒體查詢篩選': 'applyMediaQueryFilters',
  '系統對佈景模式集合進行分頁': 'paginatePatternCollection',
  '系統對修訂版本集合執行分頁': 'paginateRevisionCollection',
  '系統對分類法集合套用篩選': 'applyTaxonomyFilters',
  '系統對分類集合套用查詢條件': 'applyCategoryQueryFilters',
  '系統對區塊修訂版本套用查詢篩選': 'applyBlockRevisionQueryFilters',
  '系統對區塊集合套用查詢條件': 'applyBlockQueryFilters',
  '系統對導航': 'applyNavigationQueryFilters',
  '系統對導覽選單集合執行分頁': 'paginateNavMenuCollection',
  '系統對導覽選單集合套用查詢條件': 'applyNavMenuQueryFilters',
  '系統對文章': 'applyPostRevisionQueryFilters',
  '系統對標籤集合套用查詢篩選': 'applyTagQueryFilters',
  '系統對用戶集合執行分頁組裝': 'assembleUserPaginatedResponse',
  '系統對用戶集合套用查詢篩選': 'applyUserQueryFilters',
  '系統對留言集合套用查詢條件': 'applyCommentQueryFilters',
  '系統對選單項目': 'applyNavMenuItemQueryFilters',
  '系統對選單項目集合執行分頁': 'paginateNavMenuItemCollection',
  '系統對選單項目集合套用查詢條件': 'applyNavMenuItemCollectionQueryFilters',
  '系統對頁面': 'applyPageQueryFilters',
  '系統對頁面修訂版本集合進行分頁': 'paginatePageRevisionCollection',
  '系統對頁面集合進行排序分頁': 'sortAndPaginatePageCollection',
  '系統從 registry 取得區塊類型並套用命名空間篩選': 'getBlockTypesFromRegistry',
  '系統從外部目錄取得並篩選模式': 'getAndFilterPatternsFromDirectory',
  '系統擷取並解析網址中繼資料': 'fetchAndParseUrlMetadata',
  '系統查詢修訂版本': 'queryRevision',
  '系統查詢全域樣式': 'queryGlobalStyles',
  '系統查詢分類': 'queryCategory',
  '系統查詢分類法': 'queryTaxonomy',
  '系統查詢區塊': 'queryBlock',
  '系統查詢區塊列表可見範圍': 'resolveBlockListVisibility',
  '系統查詢合併後的模板組件列表': 'queryMergedTemplatePartList',
  '系統查詢合併後的範本列表': 'queryMergedTemplateList',
  '系統查詢外掛': 'queryPlugin',
  '系統查詢外掛列表': 'queryPluginList',
  '系統查詢外部區塊目錄': 'queryExternalBlockDirectory',
  '系統查詢媒體': 'queryMedia',
  '系統查詢字型家族': 'queryFontFamily',
  '系統查詢字型集合': 'queryFontCollection',
  '系統查詢字型集合列表': 'queryFontCollectionList',
  '系統查詢字型面': 'queryFontFace',
  '系統查詢導航': 'queryNavigation',
  '系統查詢導覽選單': 'queryNavMenu',
  '系統查詢或建立備用導覽選單': 'queryOrCreateFallbackNavMenu',
  '系統查詢所有已註冊的選單位置': 'queryAllMenuLocations',
  '系統查詢標籤': 'queryTag',
  '系統查詢模板組件修訂版本列表': 'queryTemplatePartRevisionList',
  '系統查詢用戶': 'queryUser',
  '系統查詢留言': 'queryComment',
  '系統查詢範本修訂版本列表': 'queryTemplateRevisionList',
  '系統查詢選單位置': 'queryMenuLocation',
  '系統查詢選單項目': 'queryNavMenuItem',
  '系統查詢選單項目修訂版本': 'queryNavMenuItemRevision',
  '系統查詢頁面': 'queryPage',
  '系統組裝分頁修訂版本回應': 'assemblePaginatedRevisionResponse',
  '系統組裝分頁搜尋回應': 'assemblePaginatedSearchResponse',
  '系統組裝分頁標籤回應': 'assemblePaginatedTagResponse',
  '系統組裝分類分頁回應': 'assembleCategoryPaginatedResponse',
  '系統組裝區塊分頁回應': 'assembleBlockPaginatedResponse',
  '系統組裝媒體分頁回應': 'assembleMediaPaginatedResponse',
  '系統組裝文章狀態列表回應': 'assemblePostStatusListResponse',
  '系統組裝文章類型列表回應': 'assemblePostTypeListResponse',
  '系統組裝留言分頁回應': 'assembleCommentPaginatedResponse',
  '系統解析佈景主題': 'resolveTheme',
  '系統解析佈景主題列表可見範圍': 'resolveThemeListVisibility',
  '系統解析區塊類型': 'resolveBlockType',
  '系統解析導航列表可見範圍': 'resolveNavigationListVisibility',
  '系統解析文章狀態列表可見範圍': 'resolvePostStatusListVisibility',
  '系統解析模板組件': 'resolveTemplatePart',
  '系統解析父模板組件': 'resolveParentTemplatePart',
  '系統解析父範本': 'resolveParentTemplate',
  '系統解析範本': 'resolveTemplate',
  '系統解析頁面列表可見範圍': 'resolvePageListVisibility',
  '系統載入遠端區塊模式': 'loadRemoteBlockPatterns',
  '系統過濾佈景主題列表回應欄位': 'filterThemeListResponseFields',
  '系統過濾佈景主題回應欄位': 'filterThemeResponseFields',
  '系統過濾修訂版本回應欄位': 'filterRevisionResponseFields',
  '系統過濾分類': 'filterCategoryResponseFields',
  '系統過濾區塊': 'filterBlockResponseFields',
  '系統過濾媒體': 'filterMediaResponseFields',
  '系統過濾導航': 'filterNavigationResponseFields',
  '系統過濾模板組件列表回應欄位': 'filterTemplatePartListResponseFields',
  '系統過濾模板組件回應欄位': 'filterTemplatePartResponseFields',
  '系統過濾留言': 'filterCommentResponseFields',
  '系統過濾範本修訂版本回應欄位': 'filterTemplateRevisionResponseFields',
  '系統過濾範本列表回應欄位': 'filterTemplateListResponseFields',
  '系統過濾範本回應欄位': 'filterTemplateResponseFields',
  '系統過濾頁面': 'filterPageResponseFields',
};

function findServiceForStep(stepText) {
  const all = { ...PREFIX_TO_SERVICE, ...QUERY_PREFIX_TO_SERVICE };
  const prefixes = Object.keys(all).sort((a, b) => b.length - a.length);
  for (const prefix of prefixes) {
    if (stepText.includes(prefix) || stepText.startsWith(prefix)) return all[prefix];
  }
  return null;
}

function parseStepPattern(content) {
  const whenMatch = content.match(/When\s*\(\s*['`]([^'`]+)['`]/);
  if (!whenMatch) return null;
  const fullPattern = whenMatch[1];
  // Extract param names: "requesterId {string}" -> requesterId, "title 為 {int} 字元" -> special
  const paramMatches = fullPattern.matchAll(/(\w+)\s*\{[^}]+\}/g);
  const params = [...paramMatches].map((m) => m[1]);
  return { fullPattern, params };
}

function generateImpl(filePath, content, service, stepInfo) {
  const { fullPattern, params } = stepInfo;
  const paramNames = params.map((p, i) => `param${i + 1}`).join(', ');
  const paramList = params.length ? `, ${paramNames}` : '';
  const hasInt = fullPattern.includes('{int}');
  const paramTypes = params.map((_, i) => {
    const beforeParam = fullPattern.split(`{${params[i]}}`)[0];
    return beforeParam.includes('{int}') ? 'number' : 'string';
  });
  const funcParams = params.map((_, i) => `param${i + 1}: ${paramTypes[i] || 'string'}`).join(', ');

  const idParams = ['requesterId', 'requester_id', 'pageId', 'postId', 'commentId', 'blockId', 'templateId', 'template_part_id', 'sidebar_id', 'context', 'parentId', 'parent_id', 'object_id', 'menus', 'post', 'parent', 'object'];

  let body = `    const service = this.services.${service} as { execute(cmd: unknown): Promise<unknown> };\n`;
  body += `    const cmd: Record<string, unknown> = {};\n`;
  params.forEach((p, i) => {
    const idx = i + 1;
    if (idParams.includes(p)) {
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

  return `import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '${fullPattern}',
  async function (this: CustomWorld${paramList ? `, ${funcParams}` : ''}) {
${body}  },
);
`;
}

let implemented = 0;
let skipped = 0;
let skippedPrefixes = new Set();
const files = fs.readdirSync(STEP_DIR);
for (const f of files) {
  if (!f.endsWith('.ts')) continue;
  if (f === 'validate-update-page-input.ts') continue;
  const filePath = path.join(STEP_DIR, f);
  const content = fs.readFileSync(filePath, 'utf8');
  const needsFix = content.includes("cmd['string']") || content.includes("cmd[\"string\"]") || content.includes("execute({ string:");
  if (!content.includes("throw new Error('Not yet implemented')") && !needsFix) continue;

  const stepInfo = parseStepPattern(content);
  if (!stepInfo) continue;

  const stepPrefix = stepInfo.fullPattern.split('，')[0].split(' ')[0] === '系統' ? stepInfo.fullPattern.split(/[，\s]/).slice(0, 4).join('').replace(/\{[^}]+\}/g, '') : stepInfo.fullPattern.split('，')[0];
  const service = findServiceForStep(stepInfo.fullPattern);
  if (!service) {
    skipped++;
    const p = stepInfo.fullPattern.split('，')[0];
    if (!skippedPrefixes.has(p)) {
      skippedPrefixes.add(p);
    }
    continue;
  }

  const newContent = generateImpl(filePath, content, service, stepInfo);
  fs.writeFileSync(filePath, newContent);
  implemented++;
  if (implemented <= 5) console.log('Implemented:', f, '->', service);
}
console.log('Implemented', implemented, 'files, skipped', skipped);
if (skippedPrefixes.size > 0 && skippedPrefixes.size <= 20) {
  console.log('Skipped prefixes:', [...skippedPrefixes].slice(0, 20));
}
