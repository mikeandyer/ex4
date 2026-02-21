/**
 * Cucumber-js configuration.
 * cucumber-js auto-loads all .ts files matched by `require`.
 *
 * Uses tsx for TypeScript execution (handles ESM/CJS interop seamlessly,
 * required by Prisma 7.x which generates ESM-only client).
 *
 * Uses tsconfig.cucumber.json for path aliases:
 *   @support/* → specs/features/support/*
 */

// Ensure specs/ files can resolve modules from wpnext/node_modules/
// (specs/ is a sibling directory, not under wpnext/, so Node's default
// resolution won't find packages installed here)
const path = require('path');
process.env.NODE_PATH = path.resolve(__dirname, 'node_modules') +
  ':' + (process.env.NODE_PATH || '');
require('module').Module._initPaths();

// Point tsx/tsconfig-paths to the cucumber-specific tsconfig
process.env.TSX_TSCONFIG_PATH = './tsconfig.cucumber.json';
process.env.TS_NODE_PROJECT = './tsconfig.cucumber.json';

// 共用設定（跨 profile）
const base = {
  requireModule: ['tsx/cjs', 'tsconfig-paths/register'],
  format: ['progress-bar', 'html:reports/cucumber-report.html'],
  publishQuiet: true,
};

// API Step Definitions（User-Actor / System-Actor 專用）
const apiStepDefs = '../specs/features/steps/**/*.ts';

// Frontend Step Definitions（Frontend-Actor 專用）
const frontendStepDefs = [
  '../specs/features/steps/page_setup/**/*.ts',
  '../specs/features/steps/actions/**/*.ts',
  '../specs/features/steps/visual_then/**/*.ts',
  '../specs/features/steps/state_then/**/*.ts',
  '../specs/features/steps/navigation/**/*.ts',
];

// API 測試 support（hooks.ts — DB + Server 生命週期）
const apiSupport = [
  '../specs/features/support/world.ts',
  '../specs/features/support/hooks.ts',
  '../specs/features/support/jwt-helper.ts',
];

// Frontend 測試 support（frontend-hooks.ts — Browser 生命週期）
const frontendSupport = [
  '../specs/features/support/world.ts',
  '../specs/features/support/frontend-hooks.ts',
  '../specs/features/support/jwt-helper.ts',
];

module.exports = {
  // API 測試（User-Actor / System-Actor）
  default: {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: ['../specs/features/api-endpoint/**/*.feature'],
  },
  comments: {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: ['../specs/features/api-endpoint/comments/*.feature'],
  },
  posts: {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: ['../specs/features/api-endpoint/posts/*.feature'],
  },
  'edit-site-export': {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: ['../specs/features/api-endpoint/edit-site-export/*.feature'],
  },

  // Green Light 目標功能（global-styles / global-styles-revisions / media / menu-locations）
  'gs-media-menus': {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: [
      '../specs/features/api-endpoint/global-styles/*.feature',
      '../specs/features/api-endpoint/global-styles-revisions/*.feature',
      '../specs/features/api-endpoint/media/*.feature',
      '../specs/features/api-endpoint/menu-locations/*.feature',
    ],
  },

  // 新 7 目錄 Green-Light 目標功能
  'new7': {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: [
      '../specs/features/api-endpoint/block-pattern-categories/*.feature',
      '../specs/features/api-endpoint/block-patterns/*.feature',
      '../specs/features/api-endpoint/block-directory-items/*.feature',
      '../specs/features/api-endpoint/block-types/*.feature',
      '../specs/features/api-endpoint/application-passwords/*.feature',
      '../specs/features/api-endpoint/blocks/*.feature',
      '../specs/features/api-endpoint/block-revisions/*.feature',
    ],
  },

  // 新 7 目錄 Green-Light 目標功能（pages / revisions / plugins / statuses / types / patterns）
  'pages-plugins': {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: [
      '../specs/features/api-endpoint/pages/*.feature',
      '../specs/features/api-endpoint/page-revisions/*.feature',
      '../specs/features/api-endpoint/post-revisions/*.feature',
      '../specs/features/api-endpoint/plugins/*.feature',
      '../specs/features/api-endpoint/post-statuses/*.feature',
      '../specs/features/api-endpoint/post-types/*.feature',
      '../specs/features/api-endpoint/pattern-directory-items/*.feature',
    ],
  },

  // 目標 7 目錄 Green-Light 目標功能（tags / taxonomies / themes / templates / template-parts / revisions）
  'target7': {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: [
      '../specs/features/api-endpoint/tags/*.feature',
      '../specs/features/api-endpoint/taxonomies/*.feature',
      '../specs/features/api-endpoint/themes/*.feature',
      '../specs/features/api-endpoint/templates/*.feature',
      '../specs/features/api-endpoint/template-revisions/*.feature',
      '../specs/features/api-endpoint/template-parts/*.feature',
      '../specs/features/api-endpoint/template-part-revisions/*.feature',
    ],
  },

  // Categories Green-Light 目標功能
  categories: {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: ['../specs/features/api-endpoint/categories/*.feature'],
  },

  // 目標 5 目錄 Green-Light 目標功能（users / widgets / widget-types / url-details / wp-site-health-tests）
  'target5': {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: [
      '../specs/features/api-endpoint/users/*.feature',
      '../specs/features/api-endpoint/widgets/*.feature',
      '../specs/features/api-endpoint/widget-types/*.feature',
      '../specs/features/api-endpoint/url-details/*.feature',
      '../specs/features/api-endpoint/wp-site-health-tests/*.feature',
    ],
  },


  // Nav 相關功能（nav-menus / nav-menu-items / navigations / navigation-revisions / nav-menu-item-revisions / navigation-fallback）
  nav: {
    ...base,
    require: [...apiSupport, apiStepDefs],
    paths: [
      '../specs/features/api-endpoint/nav-menus/*.feature',
      '../specs/features/api-endpoint/nav-menu-items/*.feature',
      '../specs/features/api-endpoint/navigations/*.feature',
      '../specs/features/api-endpoint/navigation-revisions/*.feature',
      '../specs/features/api-endpoint/nav-menu-item-revisions/*.feature',
      '../specs/features/api-endpoint/navigation-fallback/*.feature',
    ],
  },

  // Frontend 測試（Frontend-Actor — Playwright）
  frontend: {
    ...base,
    require: [...frontendSupport, ...frontendStepDefs],
    paths: ['../specs/features/frontend/**/*.feature'],
  },
};
