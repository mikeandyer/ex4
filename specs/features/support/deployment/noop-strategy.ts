/**
 * NoopDeploymentStrategy — 不啟動 Next.js 伺服器的策略。
 *
 * 適用於 domain-services（System-Actor）測試：
 *   - 步驟直接呼叫 Domain Service（this.services.*.execute()）與 Prisma
 *   - 不透過 HTTP 請求 API，因此不需要 Next.js 伺服器
 *
 * 使用方式：
 *   DEPLOYMENT_STRATEGY=noop npx cucumber-js --profile domain-services
 *
 * 可大幅縮短測試啟動時間（跳過 ~8 分鐘的 next dev 冷啟動）。
 */

import { DeploymentStrategy } from './deployment-strategy';

export class NoopDeploymentStrategy implements DeploymentStrategy {
  private baseUrl = 'http://localhost:3000';

  async prepare(): Promise<void> {
    // No-op: 不啟動伺服器
  }

  getBaseUrl(): string {
    return this.baseUrl;
  }

  async cleanup(): Promise<void> {
    // No-op
  }
}
