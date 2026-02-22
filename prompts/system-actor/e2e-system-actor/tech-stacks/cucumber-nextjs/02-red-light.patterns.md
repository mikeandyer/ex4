# 02 - Red Light: Code Patterns

## Step Definition 完整範例

### When + System Command（排除 Error: Not yet implemented）

```typescript
// ${STEP_DEFINITIONS_DIR}/system-commands/configure-dns.ts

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
      throw new Error('Not yet implemented'); // 重新拋出 → cucumber-js 顯示 Failed
    }
    this.lastError = error instanceof Error ? error : new Error(String(error));
    this.lastResult = null;
  }
});
```

### 錯誤範例（捕獲所有異常）

```typescript
// ❌ 錯誤：捕獲所有異常（包括 NotImplementedError → 失敗路徑意外通過）
When('系統為網站 {string} 設定 DNS', async function (this: CustomWorld, websiteId: string) {
  try {
    const result = await service.execute({ websiteId });
  } catch (error) {  // "Not yet implemented" 也被捕獲 → 假紅燈
    this.lastError = error as Error;
  }
});

// ❌ 錯誤：測試邏輯不完整
When('系統為網站 {string} 設定 DNS', async function (this: CustomWorld, websiteId: string) {
  // empty
});
```

### World 依賴取得

```typescript
// ✅ 正確：從 this (World) 取得
When('...', async function (this: CustomWorld, ...) {
  const service = this.services.configureDns;
  const prisma = this.prisma;
});

// ❌ 錯誤：自己建立實例
When('...', async function (this: CustomWorld, ...) {
  const service = new ConfigureDNSService(...); // 錯誤！
});
```

### World 跨步驟傳遞資料

```typescript
// Given
this.ids.set(websiteName, websiteId);

// When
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

// Then
assert.strictEqual(
  this.lastError,
  null,
  `預期成功，但拋出例外：${this.lastError}`,
);
```

---

## Domain Service 介面（throw Error: Not yet implemented）

```typescript
// ${SRC_DIR}/services/configure-dns-service.ts

import { EventCollector } from '@/app/ports/event-collector';
import { DNSPort } from '@/app/ports/dns-port';
import { WebsiteRepository } from '@/app/repositories/website-repository';
import { DeploymentRepository } from '@/app/repositories/deployment-repository';
import { DeploymentLogRepository } from '@/app/repositories/deployment-log-repository';

export interface ConfigureDNSCommand {
  websiteId: string;
}

export class ConfigureDNSService {
  constructor(
    private readonly websiteRepo: WebsiteRepository,
    private readonly deploymentRepo: DeploymentRepository,
    private readonly deploymentLogRepo: DeploymentLogRepository,
    private readonly dnsPort: DNSPort,
    private readonly eventCollector: EventCollector,
  ) {}

  async execute(command: ConfigureDNSCommand): Promise<void> {
    throw new Error('Not yet implemented'); // 紅燈：尚未實作
  }
}
```

---

## Port Interface（TypeScript Interface）

```typescript
// app/ports/dns-port.ts

export interface DNSPort {
  createRecord(subdomain: string, target: string): Promise<Record<string, string>>;
  checkExists(subdomain: string): Promise<boolean>;
}
```

---

## Fake 實作

```typescript
// ${HELPERS_DIR}/fake-dns.ts

import { DNSPort } from '@/app/ports/dns-port';

export class FakeDNS implements DNSPort {
  private records = new Map<string, string>();

  async createRecord(subdomain: string, target: string): Promise<Record<string, string>> {
    this.records.set(subdomain, target);
    return { subdomain, target };
  }

  async checkExists(subdomain: string): Promise<boolean> {
    return this.records.has(subdomain);
  }

  // === 測試用方法 ===

  setExistingRecords(subdomains: string[]): void {
    for (const subdomain of subdomains) {
      this.records.set(subdomain, 'existing');
    }
  }
}
```

---

## Step Definition 自動載入

cucumber-js 透過 `cucumber.js` 設定檔的 `require` 自動載入所有 `.ts` 檔案，
不需要像 Behave 的 `__init__.py` 手動匯入：

```javascript
// cucumber.js
module.exports = {
  default: {
    require: ['${STEP_DEFINITIONS_DIR}/**/*.ts', '${FEATURE_DIR}/support/**/*.ts'],
    requireModule: ['ts-node/register'],
  },
};
```

---

## Hooks 更新（紅燈階段）

紅燈階段需要在 `support/hooks.ts` 的 `Before` hook 中新增：
1. **Repositories**：新增此 feature 需要的 Repository 到 `this.repos`
2. **Fakes**：新增此 feature 需要的 Fake 到 `this.external`
3. **Domain Services**：新增此 feature 的 Service 到 `this.services`（注入 Repos + Fakes + EventCollector）

helpers 放在 `${HELPERS_DIR}/`（統一目錄），hooks.ts 透過 `import { FakeXxx } from '../helpers/fake-xxx'` 匯入。

```typescript
// ${FEATURE_DIR}/support/hooks.ts

import { Before, After } from '@cucumber/cucumber';
import { CustomWorld } from './world';
import { FakeDNS } from '../helpers/fake-dns';
import { InMemoryEventCollector } from '../helpers/in-memory-event-collector';
import { WebsiteRepository } from '@/app/repositories/website-repository';
import { ConfigureDNSService } from '@/app/services/domain-service/configure-dns-service';

Before(async function (this: CustomWorld) {
  // Prisma Client（由 BeforeAll 初始化，掛載到 World）
  // this.prisma = sharedPrisma;

  // 初始化事件收集器
  this.eventCollector = new InMemoryEventCollector();
  this.domainEvents = this.eventCollector.getEvents();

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
  };

  // 初始化 Domain Services
  this.services = {
    configureDns: new ConfigureDNSService(
      this.repos.website,
      this.repos.deployment,
      this.repos.deploymentLog,
      this.external.dns,
      this.eventCollector,
    ),
    // ...其他 services
  };

  // 初始化狀態
  this.lastError = null;
  this.lastResult = null;
  this.ids = new Map();
  this.memo = new Map();
});

After(async function (this: CustomWorld) {
  // 清空事件
  this.eventCollector.clear();

  // 清理資料庫（Scenario 隔離）
  // 使用 Prisma transaction 刪除測試資料
});
```

---

## cucumber-js 測試執行指令

```bash
# 執行該 feature 的測試，確認達到紅燈狀態
npx cucumber-js ${FEATURE_DIR}/configure-dns.feature

# 執行所有未標記 @ignore 的測試（回歸測試）
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

### 預期紅燈輸出

```bash
$ npx cucumber-js ${FEATURE_DIR}/configure-dns.feature

Feature: ConfigureDNS
  Rule: 前置（狀態）- Website 狀態必須為 DEPLOYING
    Scenario: 狀態不正確時操作失敗
      Given 系統中有以下網站：                              ✓
      When 系統為網站 "WEB-002" 設定 DNS                   ✗ (Error: Not yet implemented)
      Then 操作失敗                                        -

  Rule: 後置（狀態）- 應記錄一筆 DeploymentLog
    Scenario: 設定 DNS 成功後記錄部署日誌
      Given 系統中有以下網站：                              ✓
      When 系統為網站 "WEB-001" 設定 DNS                   ✗ (Error: Not yet implemented)
      Then 操作成功                                        -

0 scenarios passed, N failed
```

---

## Testcontainers 參考

hooks.ts 必須使用 Testcontainers 啟動 PostgreSQL：

```typescript
import { PostgreSqlContainer } from '@testcontainers/postgresql';

BeforeAll(async function () {
  const container = await new PostgreSqlContainer('postgres:15').start();
  // ...設定 DATABASE_URL 與 Prisma Client
});
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
