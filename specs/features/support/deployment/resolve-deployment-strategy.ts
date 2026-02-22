/**
 * Strategy Factory — 根據環境變數選擇 DeploymentStrategy 具體實作。
 *
 * 使用方式：
 *   DEPLOYMENT_STRATEGY=dev-server npx cucumber-js      （預設）
 *   DEPLOYMENT_STRATEGY=vercel VERCEL_URL=https://my-app.vercel.app npx cucumber-js
 *   DEPLOYMENT_STRATEGY=gke npx cucumber-js
 *
 * 新增策略只需：
 *   1. 建立新的 class implements DeploymentStrategy
 *   2. 在下方 registry 新增一行
 *   hooks.ts 和其他檔案零修改。
 */

import { DeploymentStrategy } from './deployment-strategy';
import { DevServerStrategy } from './dev-server-strategy';
import { NoopDeploymentStrategy } from './noop-strategy';
import { VercelStrategy } from './vercel-strategy';
import { GkeStrategy } from './gke-strategy';
import { config } from '../config';

/**
 * Strategy Registry — 策略名稱對應建構函式。
 * 新增策略時只需在此新增一行。
 *
 * noop: 不啟動 Next.js 伺服器，適用於 domain-services（直接呼叫 Domain Service）。
 */
const registry: Record<string, () => DeploymentStrategy> = {
  'dev-server': () => new DevServerStrategy(),
  'noop': () => new NoopDeploymentStrategy(),
  'vercel': () => new VercelStrategy(),
  'gke': () => new GkeStrategy(),
};

export function resolveDeploymentStrategy(): DeploymentStrategy {
  const strategyName = config.deployment.strategy;

  const factory = registry[strategyName];
  if (!factory) {
    const available = Object.keys(registry).join(', ');
    throw new Error(
      `未知的 DEPLOYMENT_STRATEGY: "${strategyName}"。可用的策略：${available}`,
    );
  }

  return factory();
}
