/**
 * Cucumber-js configuration.
 * 從 config.cucumber.toml 讀取設定，無硬編碼路徑。
 *
 * Uses tsx for TypeScript execution (handles ESM/CJS interop seamlessly,
 * required by Prisma 7.x which generates ESM-only client).
 *
 * Uses tsconfig.cucumber.json for path aliases:
 *   @support/* → specs/features/support/*
 */

const path = require('path');
const fs = require('fs');
const toml = require('toml');

// Ensure specs/ files can resolve modules from wpnext/node_modules/
process.env.NODE_PATH = path.resolve(__dirname, 'node_modules') +
  ':' + (process.env.NODE_PATH || '');
require('module').Module._initPaths();

// Point tsx/tsconfig-paths to the cucumber-specific tsconfig
process.env.TSX_TSCONFIG_PATH = './tsconfig.cucumber.json';
process.env.TS_NODE_PROJECT = './tsconfig.cucumber.json';

// ══ 載入 config.cucumber.toml（專案根目錄） ══
const projectRoot = path.resolve(__dirname, '..');
const configPath = path.join(projectRoot, 'config.cucumber.toml');
const raw = toml.parse(fs.readFileSync(configPath, 'utf-8'));

/**
 * 將專案根相對路徑轉為 wpnext 相對路徑（cucumber.js 在 wpnext/ 下執行）
 */
function toRequirePath(relPath) {
  return path.join('..', relPath);
}

/**
 * 解析 support 或 step_definitions 的 paths 陣列
 */
function resolvePaths(section, name) {
  const sectionObj = raw[section];
  if (!sectionObj) return [];
  const entry = sectionObj[name];
  if (!entry || !entry.paths) return [];
  const arr = Array.isArray(entry.paths) ? entry.paths : [entry.paths];
  return arr.map((p) => toRequirePath(p));
}

/**
 * 根據 profile 組裝 cucumber 設定
 */
function buildProfile(profileName) {
  const profile = raw.profiles?.[profileName];
  if (!profile) return null;

  const supportPaths = resolvePaths('support', profile.support);
  const stepDefPaths = resolvePaths('step_definitions', profile.step_definitions);
  const featurePaths = (profile.paths || []).map((p) => toRequirePath(p));

  return {
    requireModule: raw.base?.require_module || ['tsx/cjs', 'tsconfig-paths/register'],
    format: raw.base?.format || ['progress-bar', 'html:reports/cucumber-report.html'],
    publishQuiet: raw.base?.publish_quiet ?? true,
    require: [...supportPaths, ...stepDefPaths],
    paths: featurePaths,
  };
}

/**
 * 從 config 建立所有 profiles
 */
function buildAllProfiles() {
  const result = {};
  const profileNames = Object.keys(raw.profiles || {});
  for (const name of profileNames) {
    const profile = buildProfile(name);
    if (profile) result[name] = profile;
  }
  return result;
}

module.exports = buildAllProfiles();
