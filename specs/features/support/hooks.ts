/**
 * Cucumber-js 生命週期 Hooks — 管理測試環境的啟動與清理。
 *
 * 對應 ex3 Python 版本的 environment.py：
 *   BeforeAll  = before_all()
 *   Before     = before_scenario()
 *   After      = after_scenario()
 *   AfterAll   = after_all()
 *
 * 遵循開放封閉原則（OCP）：
 *   本檔案只依賴 DatabaseStrategy 和 DeploymentStrategy 介面，不依賴任何具體實作。
 *   切換策略只需設定環境變數（DATABASE_STRATEGY、DEPLOYMENT_STRATEGY），本檔案零修改。
 */

import { Before, After, BeforeAll, AfterAll, setDefaultTimeout } from '@cucumber/cucumber';

// 測試基礎設施啟動需要較長時間（Testcontainers + Next.js dev server）
setDefaultTimeout(180_000);
import { CustomWorld } from './world';
import { DatabaseStrategy } from './database/database-strategy';
import { resolveDatabaseStrategy } from './database/resolve-database-strategy';
import { DeploymentStrategy } from './deployment/deployment-strategy';
import { resolveDeploymentStrategy } from './deployment/resolve-deployment-strategy';
import { JwtHelperImpl } from './jwt-helper';

// ══ System-Actor: Domain Services（create-post） ══
import {
  CheckCreatePermissionsService,
  ValidateCreateInputService,
  InsertPostRecordService,
  SetPostAssociationsService,
  GenerateUniqueSlugService,
  CreatePostAutosaveService,
} from '../../../wpnext/src/services/create-post';

// ══ System-Actor: Domain Services（application-passwords） ══
import {
  CreateApplicationPasswordService,
  GetApplicationPasswordService,
  ListApplicationPasswordsService,
  UpdateApplicationPasswordService,
  DeleteApplicationPasswordService,
  DeleteAllApplicationPasswordsService,
} from '../../../wpnext/src/services/application-passwords';

// ══ System-Actor: Domain Services（posts-domain） ══
import {
  TrashPostService,
  ForceDeletePostService,
  RestorePostService,
  ApplyPartialUpdateService,
  UpdatePostAssociationsService,
  CheckUpdatePermissionsService,
  ValidateUpdateInputService,
  ResolvePostAccessService,
  ResolvePasswordProtectionService,
  FilterResponseByContextService,
  ResolveListVisibilityService,
  ApplyQueryFiltersService,
  BuildPaginatedResponseService,
} from '../../../wpnext/src/services/posts-domain';

// ══ System-Actor: Domain Services（blocks-domain） ══
import {
  ResolveBlockListVisibilityService,
  InsertBlockRecordService,
  TrashBlockService,
  ForceDeleteBlockService,
  ForceDeleteBlockRevisionService,
  QueryBlockService,
  UpdateBlockService,
  GenerateBlockUniqueSlugService,
  CreateBlockAutosaveService,
  ApplyBlockQueryFiltersService,
} from '../../../wpnext/src/services/blocks-domain';

// ══ System-Actor: Domain Services（categories-domain） ══
import {
  QueryCategoryService,
  InsertCategoryRecordService,
  ForceDeleteCategoryService,
  GenerateCategoryUniqueSlugService,
  ApplyCategoryQueryFiltersService,
} from '../../../wpnext/src/services/categories-domain';

// ══ System-Actor: Domain Services（taxonomies-domain） ══
import {
  QueryTaxonomyService,
  GetTaxonomyService,
  ApplyTaxonomyFiltersService,
} from '../../../wpnext/src/services/taxonomies-domain';

// ══ System-Actor: Domain Services（tags-domain） ══
import {
  InsertTagRecordService,
  UpdateTagService,
  ForceDeleteTagService,
  GenerateTagUniqueSlugService,
  ApplyTagQueryFiltersService,
} from '../../../wpnext/src/services/tags-domain';

// ══ System-Actor: Domain Services（navigation-domain） ══
import {
  QueryNavigationService,
  InsertNavigationRecordService,
  TrashNavigationService,
  RestoreNavigationService,
  ForceDeleteNavigationService,
  ForceDeleteNavigationRevisionService,
  CreateNavigationAutosaveService,
  ResolveNavigationListVisibilityService,
  ApplyNavigationQueryFiltersService,
} from '../../../wpnext/src/services/navigation-domain';

// ══ System-Actor: Domain Services（nav-menus-domain） ══
import {
  QueryNavMenuService,
  InsertNavMenuRecordService,
  ForceDeleteNavMenuService,
  AssignNavMenuLocationsService,
  UpdateMenuLocationsService,
  ApplyNavMenuQueryFiltersService,
  BuildPaginatedNavMenuResponseService,
} from '../../../wpnext/src/services/nav-menus-domain';

// ══ System-Actor: Domain Services（nav-menu-items-domain） ══
import {
  QueryNavMenuItemService,
  QueryNavMenuItemRevisionService,
  InsertNavMenuItemRecordService,
  PatchNavMenuItemService,
  ForceDeleteNavMenuItemService,
  ForceDeleteNavMenuItemRevisionService,
  CreateNavMenuItemAutosaveService,
  ApplyNavMenuItemQueryFiltersService,
} from '../../../wpnext/src/services/nav-menu-items-domain';

// ══ System-Actor: Domain Services（comments-domain） ══
import {
  InsertCommentRecordService,
  UpdatePostCommentCountService,
  ApplyCommentPartialUpdateService,
  TrashCommentService,
  ForceDeleteCommentService,
  ApplyCommentQueryFiltersService,
} from '../../../wpnext/src/services/comments-domain';

// ══ System-Actor: Domain Services（themes-domain） ══
import {
  ResolveThemeService,
  ResolveThemeListVisibilityService,
} from '../../../wpnext/src/services/themes-domain';

// ══ System-Actor: Domain Services（block-types-domain） ══
import { ResolveBlockTypeService } from '../../../wpnext/src/services/block-types-domain';

// ══ System-Actor: Domain Services（post-statuses-domain） ══
import { ResolvePostStatusListVisibilityService } from '../../../wpnext/src/services/post-statuses-domain';

// ══ System-Actor: Domain Services（templates-domain） ══
import {
  QueryMergedTemplatePartListService,
  QueryMergedTemplateListService,
  InsertTemplateRecordService,
  InsertTemplatePartRecordService,
  UpdateTemplateService,
  UpdateTemplatePartService,
  TrashTemplateService,
  TrashTemplatePartService,
  ForceDeleteTemplateService,
  ForceDeleteTemplatePartService,
  ForceDeleteTemplateRevisionService,
  ForceDeleteTemplatePartRevisionService,
  ResolveTemplatePartService,
  ResolveParentTemplatePartService,
  ResolveTemplateService,
  ResolveParentTemplateService,
} from '../../../wpnext/src/services/templates-domain';

// ══ System-Actor: Domain Services（users-domain） ══
import {
  InsertUserRecordService,
  ApplyUserUpdateService,
  ForceDeleteUserService,
  ApplyUserQueryFiltersService,
  AssembleUserPaginatedResponseService,
} from '../../../wpnext/src/services/users-domain';

// ══ System-Actor: Domain Services（site-health-domain） ══
import {
  ExecuteDotorgCommunicationTestService,
  ExecuteBackgroundUpdatesTestService,
  CheckDotorgCommunicationTestPermissionsService,
  CheckSiteHealthPermissionsService,
} from '../../../wpnext/src/services/site-health-domain';

// ══ System-Actor: Domain Services（settings-domain） ══
import {
  ReadAllSettingsService,
  ApplySettingsUpdateService,
} from '../../../wpnext/src/services/settings-domain';

// ══ System-Actor: Domain Services（users-domain） ══
import { ResolveUserListVisibilityService } from '../../../wpnext/src/services/users-domain';

// ══ System-Actor: Domain Services（pages-domain） ══
import {
  QueryPageService,
  InsertPageRecordService,
  GeneratePageUniqueSlugService,
  CreatePageAutosaveService,
  UpdatePageAssociationsService as UpdatePageAssociationsServicePage,
  ApplyPartialPageUpdateService,
  TrashPageService,
  RestorePageService,
  ForceDeletePageService,
  ForceDeletePageRevisionService,
  ApplyPageQueryFiltersService,
  CheckCreatePagePermissionsService,
  CheckUpdatePagePermissionsService as CheckUpdatePagePermissionsServicePage,
  ValidateUpdatePageInputService,
  CheckPageAutosavePermissionsService,
  ResolvePagePasswordProtectionService,
  ResolvePageListVisibilityService,
} from '../../../wpnext/src/services/pages-domain';

// ══ System-Actor: Domain Services（block-patterns-domain） ══
import {
  QueryExternalBlockDirectoryService,
  GetAllBlockPatternCategoriesService,
  GetAllBlockPatternsService,
  LoadRemoteBlockPatternsService,
} from '../../../wpnext/src/services/block-patterns-domain';

// ══ System-Actor: Domain Services（pattern-directory-items-domain） ══
import {
  GetAndFilterPatternsFromDirectoryService,
  PaginatePatternCollectionService,
} from '../../../wpnext/src/services/pattern-directory-items-domain';

// ══ System-Actor: Domain Services（revisions-domain） ══
import {
  QueryRevisionService,
  PaginateRevisionCollectionService,
  ApplyBlockRevisionQueryFiltersService,
  ApplyPostRevisionQueryFiltersService,
} from '../../../wpnext/src/services/revisions-domain';

// ══ System-Actor: Domain Services（global-styles-domain） ══
import { QueryGlobalStylesService } from '../../../wpnext/src/services/global-styles-domain';

// ══ System-Actor: Domain Services（font-families-domain） ══
import { QueryFontFamilyService } from '../../../wpnext/src/services/font-families-domain';

// ══ System-Actor: Domain Services（system-domain） ══
import { CalculateDirectorySizesService } from '../../../wpnext/src/services/system-domain';

// ══ System-Actor: Domain Services（export-site-templates-domain） ══
import { ExportSiteTemplatesService } from '../../../wpnext/src/services/export-site-templates-domain';

// ══ System-Actor: Domain Services（plugins-domain） ══
import {
  QueryPluginService,
  QueryPluginListService,
  InstallPluginFromRegistryService,
} from '../../../wpnext/src/services/plugins-domain';

// ══ System-Actor: Domain Services（media-domain） ══
import {
  QueryMediaService,
  ResolveMediaListVisibilityService,
  UpdateMediaService,
  GenerateMediaMetadataService,
  GenerateMediaUniqueSlugService,
  InsertMediaRecordService,
  TrashMediaService,
  ForceDeleteMediaService,
  ApplyMediaQueryFiltersService,
} from '../../../wpnext/src/services/media-domain';

// ══ System-Actor: Domain Services（sidebars-widgets-domain） ══
import {
  GetSidebarService,
  GetWidgetService,
  GetAllSidebarsService,
  GetAllWidgetsService,
  GetAllWidgetTypesService,
  DeriveSidebarStatusService,
  UpdateSidebarWidgetsService,
  UpdateWidgetService,
  CreateWidgetService,
  ForceDeleteWidgetService,
} from '../../../wpnext/src/services/sidebars-widgets-domain';

// ══ System-Actor: Domain Services（validation-domain） ══
import {
  ValidateBlockDirectorySearchInputService,
  ValidateSearchInputService,
  ValidateUploadMediaInputService,
  ValidateCreateWidgetInputService,
  ValidateCreatePageInputService,
} from '../../../wpnext/src/services/validation-domain';

// ══ System-Actor: Domain Services（font-collections-domain） ══
import {
  QueryFontCollectionService,
  QueryFontCollectionListService,
} from '../../../wpnext/src/services/font-collections-domain';

// ══ System-Actor: Domain Services（font-faces-domain） ══
import { QueryFontFaceService } from '../../../wpnext/src/services/font-faces-domain';

// ══ System-Actor: Domain Services（navigation-fallback-domain） ══
import { QueryOrCreateFallbackNavMenuService } from '../../../wpnext/src/services/navigation-fallback-domain';

// ══ System-Actor: Domain Services（menu-locations-domain） ══
import {
  QueryAllMenuLocationsService,
  QueryMenuLocationService,
} from '../../../wpnext/src/services/menu-locations-domain';

// ══ System-Actor: Domain Services（template-part-revisions-domain） ══
import { QueryTemplatePartRevisionListService } from '../../../wpnext/src/services/template-part-revisions-domain';

// ══ System-Actor: Domain Services（template-revisions-domain） ══
import { QueryTemplateRevisionListService } from '../../../wpnext/src/services/template-revisions-domain';

// ══ System-Actor: Domain Services（users-domain - query user access） ══
import { QueryUserAccessService } from '../../../wpnext/src/services/users-domain';

// ══ System-Actor: Domain Services（comments-domain - query comment access） ══
import { QueryCommentAccessService } from '../../../wpnext/src/services/comments-domain';

// ══ System-Actor: Domain Services（domain-stubs - permission/validation stubs） ══
import { createDomainStubServices, createNoOpPermissionServices, createAdminOnlyPermissionServices } from '../../../wpnext/src/services/domain-stubs';

// ══ 模組層級變數（整個測試 session 共用） ══
let dbStrategy: DatabaseStrategy;
let deploymentStrategy: DeploymentStrategy;

/** 02-Red-Light: 預設啟用 stub，確保所有 scenario 失敗。設 RED_LIGHT=0 可關閉（用於 03-Green-Light）。 */
const RED_LIGHT = process.env.RED_LIGHT !== '0';
function stubService() {
  return { execute: async () => { throw new Error('Not yet implemented'); } };
}

// ══ BeforeAll = before_all() ══
// 給 8 分鐘：testcontainers + Next.js 冷啟動（並行暖機所有 API 路由編譯）
BeforeAll({ timeout: 480_000 }, async function () {
  dbStrategy = resolveDatabaseStrategy();
  deploymentStrategy = resolveDeploymentStrategy();
  await dbStrategy.start();
  await deploymentStrategy.prepare();
});

// ══ Before = before_scenario() ══
Before(async function (this: CustomWorld) {
  // 將 Strategy 提供的資源注入到 World
  // 對應 ex3: context.db_session = _SessionLocal()
  this.prisma = dbStrategy.getClient();

  // 從 DeploymentStrategy 取得 base URL
  this.baseUrl = deploymentStrategy.getBaseUrl();

  // 對應 ex3: context.jwt_helper = JwtHelper()
  this.jwtHelper = new JwtHelperImpl();

  // System-Actor: 初始化 Domain Services（注入 Prisma Client）
  // RED_LIGHT=1 時，所有服務改為 stub，確保 02-Red-Light 階段所有 scenario 失敗
  // 重要：先 spread stubs，再 overlay 真實服務，確保真實服務覆蓋 stubs
  const s = (svc: { execute(cmd: unknown): Promise<unknown> }) =>
    RED_LIGHT ? (stubService() as { execute(cmd: unknown): Promise<unknown> }) : svc;
  const stubs = createDomainStubServices(this.prisma);
  const noopPermissions = RED_LIGHT ? {} : createNoOpPermissionServices(this.prisma);
  const adminOnlyPermissions = RED_LIGHT ? {} : createAdminOnlyPermissionServices(this.prisma);
  this.services = {
    ...stubs,
    ...noopPermissions,
    ...adminOnlyPermissions,
    // 真實服務覆蓋對應的 stubs
    checkCreatePermissions: s(new CheckCreatePermissionsService(this.prisma)),
    validateCreateInput: s(new ValidateCreateInputService(this.prisma)),
    insertPostRecord: s(new InsertPostRecordService(this.prisma)),
    setPostAssociations: s(new SetPostAssociationsService(this.prisma)),
    generateUniqueSlug: s(new GenerateUniqueSlugService(this.prisma)),
    createPostAutosave: s(new CreatePostAutosaveService(this.prisma)),
    trashPost: s(new TrashPostService(this.prisma)),
    forceDeletePost: s(new ForceDeletePostService(this.prisma)),
    restorePost: s(new RestorePostService(this.prisma)),
    applyPartialUpdate: s(new ApplyPartialUpdateService(this.prisma)),
    updatePostAssociations: s(new UpdatePostAssociationsService(this.prisma)),
    checkUpdatePermissions: s(new CheckUpdatePermissionsService(this.prisma)),
    validateUpdateInput: s(new ValidateUpdateInputService(this.prisma)),
    resolvePostAccess: s(new ResolvePostAccessService(this.prisma)),
    resolvePasswordProtection: s(new ResolvePasswordProtectionService(this.prisma)),
    filterResponseByContext: s(new FilterResponseByContextService(this.prisma)),
    resolveListVisibility: s(new ResolveListVisibilityService(this.prisma)),
    applyQueryFilters: s(new ApplyQueryFiltersService(this.prisma)),
    buildPaginatedResponse: s(new BuildPaginatedResponseService(this.prisma)),
    createApplicationPassword: s(new CreateApplicationPasswordService(this.prisma)),
    getApplicationPassword: s(new GetApplicationPasswordService(this.prisma)),
    listApplicationPasswords: s(new ListApplicationPasswordsService(this.prisma)),
    updateApplicationPassword: s(new UpdateApplicationPasswordService(this.prisma)),
    deleteApplicationPassword: s(new DeleteApplicationPasswordService(this.prisma)),
    deleteAllApplicationPasswords: s(new DeleteAllApplicationPasswordsService(this.prisma)),
    queryRevision: s(new QueryRevisionService(this.prisma)),
    queryGlobalStyles: s(new QueryGlobalStylesService(this.prisma)),
    queryCategory: s(new QueryCategoryService(this.prisma)),
    queryTaxonomy: s(new QueryTaxonomyService(this.prisma)),
    resolveBlockListVisibility: s(new ResolveBlockListVisibilityService(this.prisma)),
    queryMergedTemplatePartList: s(new QueryMergedTemplatePartListService(this.prisma)),
    queryMergedTemplateList: s(new QueryMergedTemplateListService(this.prisma)),
    queryPlugin: s(new QueryPluginService(this.prisma)),
    queryPluginList: s(new QueryPluginListService(this.prisma)),
    queryMedia: s(new QueryMediaService(this.prisma)),
    queryFontFamily: s(new QueryFontFamilyService(this.prisma)),
    insertBlockRecord: s(new InsertBlockRecordService(this.prisma)),
    trashBlock: s(new TrashBlockService(this.prisma)),
    forceDeleteBlock: s(new ForceDeleteBlockService(this.prisma)),
    forceDeleteBlockRevision: s(new ForceDeleteBlockRevisionService(this.prisma)),
    queryBlock: s(new QueryBlockService(this.prisma)),
    updateBlock: s(new UpdateBlockService(this.prisma)),
    generateBlockUniqueSlug: s(new GenerateBlockUniqueSlugService(this.prisma)),
    createBlockAutosave: s(new CreateBlockAutosaveService(this.prisma)),
    applyBlockQueryFilters: s(new ApplyBlockQueryFiltersService(this.prisma)),
    insertCategoryRecord: s(new InsertCategoryRecordService(this.prisma)),
    forceDeleteCategory: s(new ForceDeleteCategoryService(this.prisma)),
    getTaxonomy: s(new GetTaxonomyService(this.prisma)),
    applyTaxonomyFilters: s(new ApplyTaxonomyFiltersService(this.prisma)),
    applyCategoryQueryFilters: s(new ApplyCategoryQueryFiltersService(this.prisma)),
    generateCategoryUniqueSlug: s(new GenerateCategoryUniqueSlugService(this.prisma)),
    createUser: s(new InsertUserRecordService(this.prisma)),
    updateUser: s(new ApplyUserUpdateService(this.prisma)),
    forceDeleteUser: s(new ForceDeleteUserService(this.prisma)),
    insertTagRecord: s(new InsertTagRecordService(this.prisma)),
    updateTag: s(new UpdateTagService(this.prisma)),
    forceDeleteTag: s(new ForceDeleteTagService(this.prisma)),
    generateTagUniqueSlug: s(new GenerateTagUniqueSlugService(this.prisma)),
    applyTagQueryFilters: s(new ApplyTagQueryFiltersService(this.prisma)),
    queryNavigation: s(new QueryNavigationService(this.prisma)),
    insertNavigationRecord: s(new InsertNavigationRecordService(this.prisma)),
    trashNavigation: s(new TrashNavigationService(this.prisma)),
    restoreNavigation: s(new RestoreNavigationService(this.prisma)),
    forceDeleteNavigation: s(new ForceDeleteNavigationService(this.prisma)),
    forceDeleteNavigationRevision: s(new ForceDeleteNavigationRevisionService(this.prisma)),
    createNavigationAutosave: s(new CreateNavigationAutosaveService(this.prisma)),
    applyNavigationQueryFilters: s(new ApplyNavigationQueryFiltersService(this.prisma)),
    queryNavMenu: s(new QueryNavMenuService(this.prisma)),
    insertNavMenuRecord: s(new InsertNavMenuRecordService(this.prisma)),
    forceDeleteNavMenu: s(new ForceDeleteNavMenuService(this.prisma)),
    assignNavMenuLocations: s(new AssignNavMenuLocationsService(this.prisma)),
    updateNavMenuLocations: s(new UpdateMenuLocationsService(this.prisma)),
    applyNavMenuQueryFilters: s(new ApplyNavMenuQueryFiltersService(this.prisma)),
    paginateNavMenuCollection: s(new BuildPaginatedNavMenuResponseService(this.prisma)),
    queryNavMenuItem: s(new QueryNavMenuItemService(this.prisma)),
    queryNavMenuItemRevision: s(new QueryNavMenuItemRevisionService(this.prisma)),
    insertNavMenuItemRecord: s(new InsertNavMenuItemRecordService(this.prisma)),
    patchNavMenuItem: s(new PatchNavMenuItemService(this.prisma)),
    forceDeleteNavMenuItem: s(new ForceDeleteNavMenuItemService(this.prisma)),
    forceDeleteNavMenuItemRevision: s(new ForceDeleteNavMenuItemRevisionService(this.prisma)),
    createNavMenuItemAutosave: s(new CreateNavMenuItemAutosaveService(this.prisma)),
    applyNavMenuItemQueryFilters: s(new ApplyNavMenuItemQueryFiltersService(this.prisma)),
    insertCommentRecord: s(new InsertCommentRecordService(this.prisma)),
    updatePost: s(new UpdatePostCommentCountService(this.prisma)),
    patchComment: s(new ApplyCommentPartialUpdateService(this.prisma)),
    trashComment: s(new TrashCommentService(this.prisma)),
    forceDeleteComment: s(new ForceDeleteCommentService(this.prisma)),
    applyCommentQueryFilters: s(new ApplyCommentQueryFiltersService(this.prisma)),
    insertTemplateRecord: s(new InsertTemplateRecordService(this.prisma)),
    insertTemplatePartRecord: s(new InsertTemplatePartRecordService(this.prisma)),
    updateTemplate: s(new UpdateTemplateService(this.prisma)),
    updateTemplatePart: s(new UpdateTemplatePartService(this.prisma)),
    trashTemplate: s(new TrashTemplateService(this.prisma)),
    trashTemplatePart: s(new TrashTemplatePartService(this.prisma)),
    forceDeleteTemplate: s(new ForceDeleteTemplateService(this.prisma)),
    forceDeleteTemplatePart: s(new ForceDeleteTemplatePartService(this.prisma)),
    forceDeleteTemplateRevision: s(new ForceDeleteTemplateRevisionService(this.prisma)),
    forceDeleteTemplatePartRevision: s(new ForceDeleteTemplatePartRevisionService(this.prisma)),
    executeDotorgCommunicationTest: s(new ExecuteDotorgCommunicationTestService(this.prisma)),
    executeBackgroundUpdatesTest: s(new ExecuteBackgroundUpdatesTestService(this.prisma)),
    checkDotorgCommunicationTestPermissions: s(new CheckDotorgCommunicationTestPermissionsService(this.prisma)),
    checkSiteHealthPermissions: s(new CheckSiteHealthPermissionsService(this.prisma)),
    readAllSettings: s(new ReadAllSettingsService(this.prisma)),
    patchSiteSettings: s(new ApplySettingsUpdateService(this.prisma)),
    resolveUserListVisibility: s(new ResolveUserListVisibilityService(this.prisma)),
    applyUserQueryFilters: s(new ApplyUserQueryFiltersService(this.prisma)),
    assembleUserPaginatedResponse: s(new AssembleUserPaginatedResponseService(this.prisma)),
    resolveMediaListVisibility: s(new ResolveMediaListVisibilityService(this.prisma)),
    installPluginFromDirectory: s(new InstallPluginFromRegistryService(this.prisma)),
    setPageRelatedData: s(new UpdatePageAssociationsServicePage(this.prisma)),
    queryPage: s(new QueryPageService(this.prisma)),
    insertPageRecord: s(new InsertPageRecordService(this.prisma)),
    generatePageUniqueSlug: s(new GeneratePageUniqueSlugService(this.prisma)),
    createPageAutosave: s(new CreatePageAutosaveService(this.prisma)),
    updatePageAssociations: s(new UpdatePageAssociationsServicePage(this.prisma)),
    applyPartialPageUpdate: s(new ApplyPartialPageUpdateService(this.prisma)),
    trashPage: s(new TrashPageService(this.prisma)),
    restorePage: s(new RestorePageService(this.prisma)),
    forceDeletePage: s(new ForceDeletePageService(this.prisma)),
    forceDeletePageRevision: s(new ForceDeletePageRevisionService(this.prisma)),
    applyPageQueryFilters: s(new ApplyPageQueryFiltersService(this.prisma)),
    checkCreatePagePermissions: s(new CheckCreatePagePermissionsService(this.prisma)),
    checkUpdatePagePermissions: s(new CheckUpdatePagePermissionsServicePage(this.prisma)),
    validateUpdatePageInput: s(new ValidateUpdatePageInputService(this.prisma)),
    checkPageAutosavePermissions: s(new CheckPageAutosavePermissionsService(this.prisma)),
    resolvePagePasswordProtection: s(new ResolvePagePasswordProtectionService(this.prisma)),
    // Validation services (override no-op; throw when invalid)
    validateBlockDirectorySearchInput: s(new ValidateBlockDirectorySearchInputService(this.prisma)),
    validateSearchInput: s(new ValidateSearchInputService(this.prisma)),
    validateUploadMediaInput: s(new ValidateUploadMediaInputService(this.prisma)),
    validateCreateWidgetInput: s(new ValidateCreateWidgetInputService(this.prisma)),
    validateCreatePageInput: s(new ValidateCreatePageInputService(this.prisma)),
    // Query services (block patterns, revisions, system)
    queryExternalBlockDirectory: s(new QueryExternalBlockDirectoryService(this.prisma)),
    getAllBlockPatternCategories: s(new GetAllBlockPatternCategoriesService(this.prisma)),
    getAllBlockPatterns: s(new GetAllBlockPatternsService(this.prisma)),
    loadRemoteBlockPatterns: s(new LoadRemoteBlockPatternsService(this.prisma)),
    getAndFilterPatternsFromDirectory: s(new GetAndFilterPatternsFromDirectoryService(this.prisma)),
    paginatePatternCollection: s(new PaginatePatternCollectionService(this.prisma)),
    paginateRevisionCollection: s(new PaginateRevisionCollectionService(this.prisma)),
    applyBlockRevisionQueryFilters: s(new ApplyBlockRevisionQueryFiltersService(this.prisma)),
    applyPostRevisionQueryFilters: s(new ApplyPostRevisionQueryFiltersService(this.prisma)),
    calculateDirectorySizes: s(new CalculateDirectorySizesService(this.prisma)),
    updateMedia: s(new UpdateMediaService(this.prisma)),
    generateMediaMetadata: s(new GenerateMediaMetadataService(this.prisma)),
    generateMediaUniqueSlug: s(new GenerateMediaUniqueSlugService(this.prisma)),
    insertMediaRecord: s(new InsertMediaRecordService(this.prisma)),
    trashMedia: s(new TrashMediaService(this.prisma)),
    forceDeleteMedia: s(new ForceDeleteMediaService(this.prisma)),
    applyMediaQueryFilters: s(new ApplyMediaQueryFiltersService(this.prisma)),
    exportSiteTemplates: s(new ExportSiteTemplatesService(this.prisma)),
    getSidebar: s(new GetSidebarService(this.prisma)),
    getWidget: s(new GetWidgetService(this.prisma)),
    getAllSidebars: s(new GetAllSidebarsService(this.prisma)),
    getAllWidgets: s(new GetAllWidgetsService(this.prisma)),
    getAllWidgetTypes: s(new GetAllWidgetTypesService(this.prisma)),
    deriveSidebarStatus: s(new DeriveSidebarStatusService(this.prisma)),
    updateSidebarWidgets: s(new UpdateSidebarWidgetsService(this.prisma)),
    updateWidget: s(new UpdateWidgetService(this.prisma)),
    createWidget: s(new CreateWidgetService(this.prisma)),
    forceDeleteWidget: s(new ForceDeleteWidgetService(this.prisma)),
    // Resolve services (03-Green-Light)
    resolveTheme: s(new ResolveThemeService(this.prisma)),
    resolveThemeListVisibility: s(new ResolveThemeListVisibilityService(this.prisma)),
    resolveBlockType: s(new ResolveBlockTypeService(this.prisma)),
    resolveNavigationListVisibility: s(new ResolveNavigationListVisibilityService(this.prisma)),
    resolvePostStatusListVisibility: s(new ResolvePostStatusListVisibilityService(this.prisma)),
    resolveTemplatePart: s(new ResolveTemplatePartService(this.prisma)),
    resolveParentTemplatePart: s(new ResolveParentTemplatePartService(this.prisma)),
    resolveTemplate: s(new ResolveTemplateService(this.prisma)),
    resolveParentTemplate: s(new ResolveParentTemplateService(this.prisma)),
    resolvePageListVisibility: s(new ResolvePageListVisibilityService(this.prisma)),
    // Domain query services (10 system green light)
    queryFontCollection: s(new QueryFontCollectionService(this.prisma)),
    queryFontCollectionList: s(new QueryFontCollectionListService(this.prisma)),
    queryFontFace: s(new QueryFontFaceService(this.prisma)),
    queryOrCreateFallbackNavMenu: s(new QueryOrCreateFallbackNavMenuService(this.prisma)),
    queryAllMenuLocations: s(new QueryAllMenuLocationsService(this.prisma)),
    queryMenuLocation: s(new QueryMenuLocationService(this.prisma)),
    queryTemplatePartRevisionList: s(new QueryTemplatePartRevisionListService(this.prisma)),
    queryTemplateRevisionList: s(new QueryTemplateRevisionListService(this.prisma)),
    queryUser: s(new QueryUserAccessService(this.prisma)),
    queryComment: s(new QueryCommentAccessService(this.prisma)),
  };

  // 狀態歸零（確保每個 Scenario 從乾淨的狀態開始）
  this.lastResponse = null;
  this.queryResult = null;
  this.lastError = null;
  this.lastResult = null;
  this.ids = new Map();
  this.memo = new Map();
});

// ══ After = after_scenario() ══
After(async function (this: CustomWorld) {
  // 清空所有資料表（Strategy 負責具體的 TRUNCATE 邏輯）
  await dbStrategy.truncate();
});

// ══ AfterAll = after_all() ══
AfterAll(async function () {
  // 清理順序：先清理部署目標，再停資料庫
  await deploymentStrategy.cleanup();
  await dbStrategy.stop();
});
