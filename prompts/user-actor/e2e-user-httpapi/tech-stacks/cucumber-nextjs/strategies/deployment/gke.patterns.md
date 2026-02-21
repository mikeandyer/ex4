# DeploymentStrategy: gke

**策略名稱**：`gke`
**軸**：DeploymentStrategy（軸二）
**使用場景**：部署至 GKE Kubernetes 叢集（Staging / Production 環境驗證）

---

## TOML 設定

```toml
[deployment.gke]
namespace = "test"                          # Kubernetes namespace
manifest  = "k8s/test-deployment.yaml"      # 部署 manifest 路徑
```

## 環境變數覆蓋

| 環境變數 | 說明 |
|---------|------|
| `GKE_NAMESPACE` | 覆蓋 Kubernetes namespace |
| `GKE_MANIFEST` | 覆蓋部署 manifest 路徑 |
| `SERVER_PORT` | 覆蓋 Service port |
| `HEALTH_CHECK_TIMEOUT` | 覆蓋逾時（毫秒） |

## 前置條件

- `kubectl` 已安裝且 kubeconfig 已指向目標 GKE 叢集
- 部署 manifest 已存在於指定路徑
- Service 類型為 `LoadBalancer`（可取得外部 IP）

## 參考實作

**檔案路徑**：`specs/features/support/deployment/gke-strategy.ts`

```typescript
import { DeploymentStrategy } from './deployment-strategy';
import { execSync } from 'child_process';
import { config } from '../config';

/** 本策略的 TOML 選項型別（對應 [deployment.gke] 子表） */
interface GkeOptions {
  namespace?: string;
  manifest?: string;
  app_label?: string;
  port?: number;
  health_check_timeout?: number;
  health_check_interval?: number;
}

export class GkeStrategy implements DeploymentStrategy {
  private baseUrl: string = '';

  private get options(): GkeOptions {
    return config.deployment.options as GkeOptions;
  }

  async prepare(): Promise<void> {
    const namespace = process.env.GKE_NAMESPACE ?? this.options.namespace ?? 'test';
    const manifest = process.env.GKE_MANIFEST ?? this.options.manifest ?? 'k8s/test-deployment.yaml';
    const appLabel = this.options.app_label ?? 'wpnext';
    const port = Number(process.env.SERVER_PORT ?? this.options.port ?? 3000);

    // 步驟 1：部署到 GKE
    execSync(`kubectl apply -f ${manifest} -n ${namespace}`, {
      stdio: 'pipe',
    });

    // 步驟 2：等待 Pod ready
    execSync(
      `kubectl wait --for=condition=ready pod -l app=${appLabel} -n ${namespace} --timeout=120s`,
      { stdio: 'pipe' },
    );

    // 步驟 3：取得 Service 外部 IP
    const ip = execSync(
      `kubectl get svc ${appLabel} -n ${namespace} -o jsonpath='{.status.loadBalancer.ingress[0].ip}'`,
      { encoding: 'utf-8' },
    ).trim().replace(/'/g, '');

    if (!ip) {
      throw new Error(
        `無法取得 Service ${appLabel} 的外部 IP（namespace: ${namespace}）。請確認 Service 類型為 LoadBalancer。`,
      );
    }

    this.baseUrl = `http://${ip}:${port}`;
    await this.waitForReady();
  }

  getBaseUrl(): string {
    return this.baseUrl;
  }

  async cleanup(): Promise<void> {
    const namespace = process.env.GKE_NAMESPACE ?? this.options.namespace ?? 'test';
    const manifest = process.env.GKE_MANIFEST ?? this.options.manifest ?? 'k8s/test-deployment.yaml';

    try {
      execSync(`kubectl delete -f ${manifest} -n ${namespace}`, {
        stdio: 'pipe',
      });
    } catch {
      // 清理失敗不應導致測試報錯（資源可能已被刪除）
    }
  }

  private async waitForReady(): Promise<void> {
    const timeout = Number(
      process.env.HEALTH_CHECK_TIMEOUT
      ?? this.options.health_check_timeout
      ?? 60_000,
    );
    const interval = Number(this.options.health_check_interval ?? 2000);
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
      `GKE 上的應用程式未在 ${timeout}ms 內啟動（${this.baseUrl}）`,
    );
  }
}
```

## Registry 註冊

```typescript
// resolve-deployment-strategy.ts
'gke': () => new GkeStrategy(),
```

## 使用方式

```bash
DEPLOYMENT_STRATEGY=gke npx cucumber-js

# 指定 namespace 和 manifest
DEPLOYMENT_STRATEGY=gke GKE_NAMESPACE=staging GKE_MANIFEST=k8s/staging.yaml npx cucumber-js
```
