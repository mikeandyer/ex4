# DeploymentStrategy: vercel

**策略名稱**：`vercel`
**軸**：DeploymentStrategy（軸二）
**使用場景**：對已部署的 Vercel 應用程式執行 E2E 測試（Preview / Production 部署驗證）

---

## TOML 設定

```toml
[deployment.vercel]
deployment_url = ""                         # Vercel 部署 URL（環境變數：VERCEL_URL）
```

## 環境變數覆蓋

| 環境變數 | 說明 |
|---------|------|
| `VERCEL_URL` | Vercel 部署 URL（必要） |
| `HEALTH_CHECK_TIMEOUT` | 覆蓋逾時（毫秒） |

## 前置條件

- Vercel 應用程式已部署且可存取
- `VERCEL_URL` 已設定（環境變數或 TOML）

## 參考實作

**檔案路徑**：`specs/features/support/deployment/vercel-strategy.ts`

```typescript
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
```

## Registry 註冊

```typescript
// resolve-deployment-strategy.ts
'vercel': () => new VercelStrategy(),
```

## 使用方式

```bash
DEPLOYMENT_STRATEGY=vercel VERCEL_URL=https://my-app.vercel.app npx cucumber-js
```
