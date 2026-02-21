/**
 * DeploymentStrategy 介面 — 應用程式部署目標的抽象層。
 *
 * 遵循開放封閉原則（OCP）：
 * hooks.ts 只依賴這個介面，不依賴任何具體實作。
 * 新增部署策略（如 Docker Container、Kubernetes）只需：
 *   1. 建立新的 class implements DeploymentStrategy
 *   2. 在 resolve-deployment-strategy.ts 的 registry 新增一行
 *   hooks.ts 零修改。
 */

export interface DeploymentStrategy {
  /**
   * 準備部署目標（啟動 dev server 或驗證遠端 URL）。
   */
  prepare(): Promise<void>;

  /**
   * 取得應用程式 URL（供 World.baseUrl 使用）。
   */
  getBaseUrl(): string;

  /**
   * 清理資源（停止 dev server 或 no-op）。
   */
  cleanup(): Promise<void>;
}
