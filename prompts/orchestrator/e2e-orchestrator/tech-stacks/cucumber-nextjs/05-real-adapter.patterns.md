# 05 Real Adapter — Code Patterns (cucumber-nextjs)

> 對應核心文件：`05-Orchestrator-Real-Adapter.core.md`

## 前置條件檔案檢查

確認以下檔案存在：

```
${HELPERS_DIR}/adapter-strategy.ts        ← Interface
${HELPERS_DIR}/fake-adapter-strategy.ts   ← Fake Strategy
${HELPERS_DIR}/real-adapter-strategy.ts   ← Real Strategy
${ADAPTERS_DIR}/real-*.ts                 ← Real Adapter 實作
```

## 測試指令

### Fake 模式回歸確認

```bash
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

### Phase A — Happy-Path 驗證（Real Adapter 模式）

```bash
# 子管線：InstallWordPressPipeline — Happy Path
ADAPTER_STRATEGY=real npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/install-wordpress-pipeline.feature --name "系統完成 InstallWordPress 子管線"

# 子管線：ConfigureDNSPipeline — Happy Path
ADAPTER_STRATEGY=real npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/configure-dns-pipeline.feature --name "系統完成 ConfigureDNS 子管線"

# 頂層管線：DeploymentPipeline — Happy Path
ADAPTER_STRATEGY=real npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "系統完成完整部署流程"
```

### Phase B — 所有 Scenarios 驗證（Real Adapter 模式）

```bash
# 子管線：InstallWordPressPipeline — All Scenarios
ADAPTER_STRATEGY=real npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/install-wordpress-pipeline.feature

# 子管線：ConfigureDNSPipeline — All Scenarios
ADAPTER_STRATEGY=real npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/configure-dns-pipeline.feature

# 頂層管線：DeploymentPipeline — All Scenarios
ADAPTER_STRATEGY=real npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature
```

### 完成驗證

```bash
# Fake 模式回歸測試
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"

# Real Adapter 模式 — Orchestrator Features
ADAPTER_STRATEGY=real npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/

# Real Adapter 模式 — 全部 Features（完整回歸）
ADAPTER_STRATEGY=real npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

## Docker/Testcontainers 相關

### Docker 網路拓撲問題

```typescript
// 確認 RealDocker 收到的 mysqlNetworkPort 是 MySQL Testcontainer 的實際 mapped port
// WordPress 容器透過 host.docker.internal:{port} 連 MySQL
```

### 操作時序問題

```typescript
// 確認 RealDocker.checkHttp() 有足夠的重試次數和間隔
// Real 模式下容器啟動較慢，需要重試
```

### setAvailable() 一致性

```typescript
// Real Adapter 的 _availableOverride 邏輯
export class RealInfrastructure implements InfrastructurePort {
  private availableOverride: boolean | null = null;

  setAvailable(available: boolean): void {
    this.availableOverride = available;
  }

  async isAvailable(): Promise<boolean> {
    if (this.availableOverride !== null) {
      return this.availableOverride;
    }
    // 真實檢查邏輯
    // ...
  }
}
```

### 資源清理順序

```typescript
// RealAdapterStrategy.cleanupScenario() 的清理順序
// 先 Docker → 再 DNS → 再 Nginx → 最後 MySQL
```

### 環境變數載入

```typescript
// RealAdapterStrategy.setup() 中使用 dotenv
import dotenv from 'dotenv';

export class RealAdapterStrategy implements AdapterStrategy {
  async setup(): Promise<void> {
    dotenv.config();
    // ...
  }
}
```

## Next.js Dev Server 啟動（Real Adapter 模式整合測試用）

```bash
# 如果整合測試需要真實 HTTP server
ADAPTER_STRATEGY=real npx next dev --port 3000
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
**前置階段**：System-Actor 05-Infrastructure-Tech-Stack-Discovery + 06-Real-Adapter
