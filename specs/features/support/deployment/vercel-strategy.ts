/**
 * VercelStrategy — 連接到已部署的 Vercel 應用程式的具體策略。
 *
 * 生命週期：
 *   prepare()    → 取得 Vercel 部署 URL → 等待應用程式 ready
 *   getBaseUrl()  → 回傳 Vercel 部署 URL
 *   cleanup()    → 無操作（Vercel 為託管服務，不需本地清理）
 *
 * 使用方式：
 *   DEPLOYMENT_STRATEGY=vercel VERCEL_URL=https://my-app.vercel.app npx cucumber-js
 */

import { DeploymentStrategy } from './deployment-strategy';
import { config } from '../config';

/** 本策略的 TOML 選項型別（對應 [deployment.vercel] 子表） */
interface VercelOptions {
  deployment_url?: string;
  health_check_timeout?: number;
  health_check_interval?: number;
}

export class VercelStrategy implements DeploymentStrategy {
  private baseUrl: string = '';

  private get options(): VercelOptions {
    return config.deployment.options as VercelOptions;
  }

  async prepare(): Promise<void> {
    this.baseUrl = process.env.VERCEL_URL ?? this.options.deployment_url ?? '';

    if (!this.baseUrl) {
      throw new Error(
        'Vercel 部署 URL 未設定。請設定環境變數 VERCEL_URL 或在 test-config.toml 的 [deployment.vercel] 設定 deployment_url。',
      );
    }

    // 確保 URL 包含 protocol
    if (!this.baseUrl.startsWith('http')) {
      this.baseUrl = `https://${this.baseUrl}`;
    }

    await this.waitForReady();
  }

  getBaseUrl(): string {
    return this.baseUrl;
  }

  async cleanup(): Promise<void> {
    // Vercel 為託管服務，不需本地清理
  }

  /**
   * 輪詢 health check，確認 Vercel 部署可達。
   */
  private async waitForReady(): Promise<void> {
    const timeout = Number(
      process.env.HEALTH_CHECK_TIMEOUT
      ?? this.options.health_check_timeout
      ?? 30_000,
    );
    const interval = Number(this.options.health_check_interval ?? 1000);
    const deadline = Date.now() + timeout;

    while (Date.now() < deadline) {
      try {
        await fetch(this.baseUrl);
        return;
      } catch {
        await new Promise((r) => setTimeout(r, interval));
      }
    }

    throw new Error(
      `Vercel 部署未在 ${timeout}ms 內回應（${this.baseUrl}）`,
    );
  }
}
