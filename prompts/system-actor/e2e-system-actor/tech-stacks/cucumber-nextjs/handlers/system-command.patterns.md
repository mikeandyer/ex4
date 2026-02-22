# System-Command-Handler Patterns (TypeScript cucumber-js)

## Import Pattern

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
```

## Service Retrieval Pattern

```typescript
// 從 this.services 取得 Domain Service
const service = this.services.configureWordPress;
```

## Try/Catch Execution Pattern

```typescript
try {
  const result = await service.execute({ websiteId });
  this.lastResult = result;
  this.lastError = null;
} catch (error) {
  if (error instanceof Error && error.message === 'Not yet implemented') {
    throw new Error('Not yet implemented'); // 重新拋出 → cucumber-js 顯示 Failed
  }
  this.lastError = error instanceof Error ? error : new Error(String(error));
  this.lastResult = null;
}
```

---

## R1: 不使用 HTTP

```typescript
// ✅ 正確：直接呼叫 Service
const result = await this.services.configureDns.execute({ websiteId });

// ❌ 錯誤：使用 HTTP
const response = await fetch('/api/v1/deploy/configure-dns', { ... });
```

## R2: 使用 try/catch 包裹（排除 Not yet implemented）

```typescript
// ✅ 正確：try/catch
try {
  const result = await service.execute({ websiteId });
  this.lastResult = result;
  this.lastError = null;
} catch (error) {
  if (error instanceof Error && error.message === 'Not yet implemented') {
    throw new Error('Not yet implemented'); // 重新拋出 → cucumber-js 顯示 Failed
  }
  this.lastError = error instanceof Error ? error : new Error(String(error));
  this.lastResult = null;
}

// ❌ 錯誤：沒有 try/catch
const result = await service.execute({ websiteId }); // 異常會直接導致測試 crash

// ❌ 錯誤：捕獲所有異常（包括 Not yet implemented）
try {
  const result = await service.execute({ websiteId });
} catch (error) { // "Not yet implemented" 也會被捕獲 → 失敗路徑意外通過
  this.lastError = error as Error;
}
```

## R3: 不在 When 中驗證

```typescript
// ✅ 正確：不驗證，只儲存
this.lastResult = result;

// ❌ 錯誤：在 When 中驗證
assert.ok(result); // 應該在 Then 中驗證
```

## R4: 從 this.services 取得 Service

```typescript
// ✅ 正確：從 this.services 取得
const service = this.services.configureWordPress;

// ❌ 錯誤：自己創建
const service = new ConfigureWordPressService(...);
```

## R5: Domain Events 自動收集

```typescript
// Service 內部（綠燈階段實作）：
this.eventCollector.emit({
  type: 'DeploymentCompleted',
  websiteId,
  // ...
});

// Then 步驟驗證：
const events = this.domainEvents; // 自動包含所有已發送的事件
```

## R6: "Not yet implemented" 必須重新拋出

`Error('Not yet implemented')` 代表「尚未實作」，不是業務邏輯的失敗。必須：
1. **不被一般 catch 捕獲**（否則失敗路徑意外通過）
2. **重新拋出**（確保 cucumber-js 顯示 **Failed**）

```typescript
// ✅ 正確：檢查並重新拋出
try {
  const result = await service.execute({ websiteId });
  this.lastResult = result;
  this.lastError = null;
} catch (error) {
  if (error instanceof Error && error.message === 'Not yet implemented') {
    throw new Error('Not yet implemented'); // 重新拋出
  }
  this.lastError = error instanceof Error ? error : new Error(String(error));
  this.lastResult = null;
}

// ❌ 錯誤：所有異常都存入 lastError
try {
  const result = await service.execute({ websiteId });
} catch (error) {
  this.lastError = error as Error; // "Not yet implemented" 也會被存入 → 意外通過
}
```

## R7: Service 方法命名

```typescript
// ✅ 正確：統一使用 execute()
await service.execute({ websiteId });

// ❌ 錯誤：不同的方法名
await service.configureWordPress(websiteId);
await service.run(websiteId);
```

---

## Pattern Examples (TypeScript cucumber-js)

### Pattern 1: 配置基礎設施（帶多參數）

```gherkin
When 系統為網站 "WEB-001" 配置基礎設施，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When(
  '系統為網站 {string} 配置基礎設施，CPU {int} 核、記憶體 {string}、儲存 {string}，類型 {string}',
  async function (this: CustomWorld, websiteId: string, cpu: number, memory: string, storage: string, infraType: string) {
    const service = this.services.provisionInfrastructure;

    try {
      const result = await service.execute({
        websiteId,
        cpu,
        memory,
        storage,
        infrastructureType: infraType,
      });
      this.lastResult = result;
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw new Error('Not yet implemented');
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
```

### Pattern 2: 安裝 WordPress（單參數）

```gherkin
When 系統為網站 "WEB-001" 安裝 WordPress
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('系統為網站 {string} 安裝 WordPress', async function (this: CustomWorld, websiteId: string) {
  const service = this.services.installWordPress;

  try {
    const result = await service.execute({ websiteId });
    this.lastResult = result;
    this.lastError = null;
  } catch (error) {
    if (error instanceof Error && error.message === 'Not yet implemented') {
      throw new Error('Not yet implemented');
    }
    this.lastError = error instanceof Error ? error : new Error(String(error));
    this.lastResult = null;
  }
});
```

### Pattern 3: 設定 WordPress（單參數）

```gherkin
When 系統為網站 "WEB-001" 設定 WordPress
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('系統為網站 {string} 設定 WordPress', async function (this: CustomWorld, websiteId: string) {
  const service = this.services.configureWordPress;

  try {
    const result = await service.execute({ websiteId });
    this.lastResult = result;
    this.lastError = null;
  } catch (error) {
    if (error instanceof Error && error.message === 'Not yet implemented') {
      throw new Error('Not yet implemented');
    }
    this.lastError = error instanceof Error ? error : new Error(String(error));
    this.lastResult = null;
  }
});
```

### Pattern 4: 設定 DNS（單參數）

```gherkin
When 系統為網站 "WEB-001" 設定 DNS
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('系統為網站 {string} 設定 DNS', async function (this: CustomWorld, websiteId: string) {
  const service = this.services.configureDns;

  try {
    const result = await service.execute({ websiteId });
    this.lastResult = result;
    this.lastError = null;
  } catch (error) {
    if (error instanceof Error && error.message === 'Not yet implemented') {
      throw new Error('Not yet implemented');
    }
    this.lastError = error instanceof Error ? error : new Error(String(error));
    this.lastResult = null;
  }
});
```

---

## Service Structure Pattern

```typescript
// ${SRC_DIR}/services/configure-wordpress-service.ts

import { WebsiteRepository } from '@/app/repositories/website-repository';
import { DeploymentRepository } from '@/app/repositories/deployment-repository';
import { DeploymentLogRepository } from '@/app/repositories/deployment-log-repository';
import { WordPressPort } from '@/app/ports/wordpress-port';
import { EventCollector } from '@/app/ports/event-collector';

export interface ConfigureWordPressCommand {
  websiteId: string;
}

export class ConfigureWordPressService {
  constructor(
    private readonly websiteRepo: WebsiteRepository,
    private readonly deploymentRepo: DeploymentRepository,
    private readonly deploymentLogRepo: DeploymentLogRepository,
    private readonly wordpressPort: WordPressPort,
    private readonly eventCollector: EventCollector,
  ) {}

  async execute(command: ConfigureWordPressCommand): Promise<void> {
    throw new Error('Not yet implemented'); // 紅燈：尚未實作
  }
}
```

## Port/Adapter Pattern

Domain Service 依賴 Port Interface，測試注入 Fake Implementation：

```typescript
// app/ports/wordpress-port.ts
export interface WordPressPort {
  checkStatus(websiteId: string): Promise<string>;
  configure(websiteId: string, siteName: string, theme: string): Promise<Record<string, unknown>>;
}
```

---

## Service Directory Organization

```
# 放置位置見 ${ARCHITECTURE_PATH}
app/services/
├── website-service.ts                       # 已存在（api-actor）
└── <service-module>/                        # 匹配 API endpoint 名稱
    ├── index.ts
    ├── provision-infrastructure-service.ts     # ProvisionInfrastructure
    ├── install-wordpress-service.ts            # InstallWordPress
    ├── configure-wordpress-service.ts          # ConfigureWordPress
    └── configure-dns-service.ts               # ConfigureDNS
```

## hooks.ts Initialization Pattern

在 `hooks.ts` 的 `Before` hook 中初始化 Services：

```typescript
Before(async function (this: CustomWorld) {
  // ... prisma 初始化 ...

  // 初始化 Repositories
  this.repos = {
    website: new WebsiteRepository(this.prisma),
    deployment: new DeploymentRepository(this.prisma),
    deploymentLog: new DeploymentLogRepository(this.prisma),
  };

  // 初始化外部服務 Fakes
  this.external = {
    infrastructure: new FakeInfrastructure(),
    wordpress: new FakeWordPress(),
    dns: new FakeDNS(),
    database: new FakeDatabase(),
  };

  // 初始化 Domain Services
  this.services = {
    provisionInfrastructure: new ProvisionInfrastructureService(
      this.repos.website,
      this.repos.deployment,
      this.repos.deploymentLog,
      this.external.infrastructure,
      this.eventCollector,
    ),
    installWordPress: new InstallWordPressService(/* ... */),
    configureWordPress: new ConfigureWordPressService(/* ... */),
    configureDns: new ConfigureDNSService(/* ... */),
  };
});
```

## cucumber-js Parameter Type Annotations

cucumber-js 支援在步驟定義中使用型別標註：

- `{string}` — 字串（Gherkin 中用引號）
- `{int}` — 整數
- `{float}` — 浮點數
- `{word}` — 單字（不含空格）

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── system-commands/          # System-Actor Command Step Definitions
    ├── provision-infrastructure.ts
    ├── install-wordpress.ts
    ├── configure-wordpress.ts
    └── configure-dns.ts
```

## Test Commands

```bash
# 執行所有 System-Actor 測試
npx cucumber-js specs/features/

# 執行特定 feature
npx cucumber-js specs/features/api-endpoint/deploy/provision-infrastructure.feature
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
