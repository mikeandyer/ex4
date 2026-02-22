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
  InsertBlockRecordService,
  ForceDeleteBlockService,
  QueryBlockService,
} from '../../../wpnext/src/services/blocks-domain';

// ══ System-Actor: Domain Services（categories-domain） ══
import {
  InsertCategoryRecordService,
  ForceDeleteCategoryService,
} from '../../../wpnext/src/services/categories-domain';

// ══ System-Actor: Domain Services（tags-domain） ══
import { InsertTagRecordService } from '../../../wpnext/src/services/tags-domain';

// ══ System-Actor: Domain Services（navigation-domain） ══
import {
  QueryNavigationService,
  InsertNavigationRecordService,
} from '../../../wpnext/src/services/navigation-domain';

// ══ System-Actor: Domain Services（nav-menus-domain） ══
import {
  QueryNavMenuService,
  InsertNavMenuRecordService,
} from '../../../wpnext/src/services/nav-menus-domain';

// ══ System-Actor: Domain Services（nav-menu-items-domain） ══
import {
  QueryNavMenuItemService,
  QueryNavMenuItemRevisionService,
  InsertNavMenuItemRecordService,
} from '../../../wpnext/src/services/nav-menu-items-domain';

// ══ System-Actor: Domain Services（comments-domain） ══
import { InsertCommentRecordService } from '../../../wpnext/src/services/comments-domain';

// ══ System-Actor: Domain Services（templates-domain） ══
import {
  InsertTemplateRecordService,
  InsertTemplatePartRecordService,
} from '../../../wpnext/src/services/templates-domain';

// ══ System-Actor: Domain Services（site-health-domain） ══
import {
  ExecuteDotorgCommunicationTestService,
  ExecuteBackgroundUpdatesTestService,
} from '../../../wpnext/src/services/site-health-domain';

// ══ System-Actor: Domain Services（pages-domain） ══
import {
  QueryPageService,
  InsertPageRecordService,
  UpdatePageAssociationsService as UpdatePageAssociationsServicePage,
  ApplyPartialPageUpdateService,
  TrashPageService,
  RestorePageService,
  ForceDeletePageService,
  ApplyPageQueryFiltersService,
  CheckCreatePagePermissionsService,
  CheckUpdatePagePermissionsService as CheckUpdatePagePermissionsServicePage,
  ValidateUpdatePageInputService,
  CheckPageAutosavePermissionsService,
  ResolvePagePasswordProtectionService,
} from '../../../wpnext/src/services/pages-domain';

// ══ System-Actor: Domain Services（domain-stubs - permission/validation stubs） ══
import { createDomainStubServices, createNoOpPermissionServices } from '../../../wpnext/src/services/domain-stubs';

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
  this.services = {
    ...stubs,
    ...noopPermissions,
    // 真實服務覆蓋對應的 stubs
    checkCreatePermissions: s(new CheckCreatePermissionsService(this.prisma)),
    validateCreateInput: s(new ValidateCreateInputService(this.prisma)),
    insertPostRecord: s(new InsertPostRecordService(this.prisma)),
    setPostAssociations: s(new SetPostAssociationsService(this.prisma)),
    generateUniqueSlug: s(new GenerateUniqueSlugService(this.prisma)),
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
    insertBlockRecord: s(new InsertBlockRecordService(this.prisma)),
    forceDeleteBlock: s(new ForceDeleteBlockService(this.prisma)),
    queryBlock: s(new QueryBlockService(this.prisma)),
    insertCategoryRecord: s(new InsertCategoryRecordService(this.prisma)),
    forceDeleteCategory: s(new ForceDeleteCategoryService(this.prisma)),
    insertTagRecord: s(new InsertTagRecordService(this.prisma)),
    queryNavigation: s(new QueryNavigationService(this.prisma)),
    insertNavigationRecord: s(new InsertNavigationRecordService(this.prisma)),
    queryNavMenu: s(new QueryNavMenuService(this.prisma)),
    insertNavMenuRecord: s(new InsertNavMenuRecordService(this.prisma)),
    queryNavMenuItem: s(new QueryNavMenuItemService(this.prisma)),
    queryNavMenuItemRevision: s(new QueryNavMenuItemRevisionService(this.prisma)),
    insertNavMenuItemRecord: s(new InsertNavMenuItemRecordService(this.prisma)),
    insertCommentRecord: s(new InsertCommentRecordService(this.prisma)),
    insertTemplateRecord: s(new InsertTemplateRecordService(this.prisma)),
    insertTemplatePartRecord: s(new InsertTemplatePartRecordService(this.prisma)),
    executeDotorgCommunicationTest: s(new ExecuteDotorgCommunicationTestService(this.prisma)),
    executeBackgroundUpdatesTest: s(new ExecuteBackgroundUpdatesTestService(this.prisma)),
    queryPage: s(new QueryPageService(this.prisma)),
    insertPageRecord: s(new InsertPageRecordService(this.prisma)),
    updatePageAssociations: s(new UpdatePageAssociationsServicePage(this.prisma)),
    applyPartialPageUpdate: s(new ApplyPartialPageUpdateService(this.prisma)),
    trashPage: s(new TrashPageService(this.prisma)),
    restorePage: s(new RestorePageService(this.prisma)),
    forceDeletePage: s(new ForceDeletePageService(this.prisma)),
    applyPageQueryFilters: s(new ApplyPageQueryFiltersService(this.prisma)),
    checkCreatePagePermissions: s(new CheckCreatePagePermissionsService(this.prisma)),
    checkUpdatePagePermissions: s(new CheckUpdatePagePermissionsServicePage(this.prisma)),
    validateUpdatePageInput: s(new ValidateUpdatePageInputService(this.prisma)),
    checkPageAutosavePermissions: s(new CheckPageAutosavePermissionsService(this.prisma)),
    resolvePagePasswordProtection: s(new ResolvePagePasswordProtectionService(this.prisma)),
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
