# 06 Real Adapter — Code Patterns (cucumber-js + Next.js)

> 本文件包含 06-System-Real-Adapter 的框架特定程式碼範例、工具命令與檔案路徑慣例。
> 核心方法論請參閱：`../../06-System-Real-Adapter.core.md`

---

## AdapterStrategy Interface

```typescript
// ${HELPERS_DIR}/adapter-strategy.ts

export interface AdapterStrategy {
  setup(): Promise<void>;
  createExternals(): ExternalServices;
  cleanupScenario(externals: ExternalServices): Promise<void>;
  teardown(): Promise<void>;
}

export interface ExternalServices {
  [key: string]: unknown;
}
```

---

## createExternals() 用法

`createExternals()` 回傳一個物件，將所有 adapter 實例掛載在上面：

```typescript
createExternals(): ExternalServices {
  return {
    mysql: this._mysql,
    docker: this._docker,
    wordpress: this._wordpress,
    // ...
  };
}
```

---

## Strategy Factory（resolveAdapterStrategy）

```typescript
// ${HELPERS_DIR}/strategy-factory.ts

import { AdapterStrategy } from './adapter-strategy';
import { FakeAdapterStrategy } from './fake-adapter-strategy';
import { RealAdapterStrategy } from './real-adapter-strategy';

export function resolveAdapterStrategy(): AdapterStrategy {
  /** 根據環境變數選擇具體 Strategy。if/else 只出現在這裡。 */
  const mode = process.env.ADAPTER_STRATEGY ?? 'fake';
  const registry: Record<string, new () => AdapterStrategy> = {
    fake: FakeAdapterStrategy,
    real: RealAdapterStrategy,
    // 未來擴展：只需在此新增一行，hooks.ts 零修改
    // gke: GKEAdapterStrategy,
    // staging: StagingAdapterStrategy,
  };
  const Cls = registry[mode];
  if (!Cls) {
    throw new Error(`Unknown adapter strategy: ${mode}`);
  }
  return new Cls();
}
```

---

## hooks.ts 生命週期 Hooks

```typescript
// ${FEATURE_DIR}/support/hooks.ts

import { BeforeAll, Before, After, AfterAll } from '@cucumber/cucumber';
import { resolveAdapterStrategy } from '../helpers/strategy-factory';
import { AdapterStrategy } from '../helpers/adapter-strategy';
import { CustomWorld } from './world';

let adapterStrategy: AdapterStrategy;

// BeforeAll
BeforeAll(async function () {
  adapterStrategy = resolveAdapterStrategy();
  await adapterStrategy.setup();
});

// Before（每個 Scenario）
Before(async function (this: CustomWorld) {
  this.external = adapterStrategy.createExternals();
});

// After（每個 Scenario）
After(async function (this: CustomWorld) {
  await adapterStrategy.cleanupScenario(this.external);
});

// AfterAll
AfterAll(async function () {
  await adapterStrategy.teardown();
});
```

**OCP 保證**：新增 Strategy 時，只需建立新類別 + 在 `strategy-factory.ts` 的 registry 新增一行。`hooks.ts` 永遠不需修改。

---

## 環境變數切換模式

```bash
# Fake 模式（預設）
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"

# Real Adapter 模式
ADAPTER_STRATEGY=real npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"

# 逐一 Feature 驗證（Real 模式）
ADAPTER_STRATEGY=real npx cucumber-js ${FEATURE_DIR}/<feature1>.feature
ADAPTER_STRATEGY=real npx cucumber-js ${FEATURE_DIR}/<feature2>.feature
```

### process.env 模式

```typescript
const mode = process.env.ADAPTER_STRATEGY ?? 'fake';
```

---

## 完成驗證命令

```bash
# Fake 模式回歸測試
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"

# Real Adapter 模式
ADAPTER_STRATEGY=real npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

兩種模式都必須 100% 通過。

---

## Real Adapter TypeScript 類別結構

```typescript
// app/adapters/real-<port-name>.ts

export class Real<PortName> implements <PortName>Port {
  private _host: string;
  private _port: number;
  private _availableOverride: boolean | null = null;
  private _createdResources: string[] = [];

  constructor(host: string, port: number) {
    this._host = host;
    this._port = port;
  }

  // --- Port Interface 方法 ---
  async isAvailable(): Promise<boolean> {
    if (this._availableOverride !== null) {
      return this._availableOverride;
    }
    // 真實連線檢查
    // ...
  }

  async someMethod(arg: string): Promise<Record<string, unknown>> {
    // 真實實作
    // ...
  }

  // --- 測試支援方法 ---
  setAvailable(available: boolean): void {
    this._availableOverride = available;
  }

  async cleanup(): Promise<void> {
    for (const resource of this._createdResources) {
      // 清理真實資源
      // ...
    }
    this._createdResources = [];
    this._availableOverride = null;
  }
}
```

---

## 檔案路徑慣例

### Real Adapter 檔案

```
app/adapters/real-*.ts
```

例如：
- `app/adapters/real-mysql.ts`
- `app/adapters/real-docker.ts`
- `app/adapters/real-wordpress.ts`

### Strategy Pattern 檔案

```
${HELPERS_DIR}/adapter-strategy.ts        — AdapterStrategy Interface
${HELPERS_DIR}/fake-adapter-strategy.ts   — FakeAdapterStrategy
${HELPERS_DIR}/real-adapter-strategy.ts   — RealAdapterStrategy
${HELPERS_DIR}/strategy-factory.ts        — Strategy Factory (registry)
```

### 測試輔助檔案

```
${HELPERS_DIR}/
```

---

## package.json 更新

從 `${INFRA_DECISION_PATH}` 收集所有 Real Port 的 Node.js 套件，新增到 `package.json`：

```json
{
  "dependencies": {
    "mysql2": "^3.7.0",
    "dockerode": "^4.0.0",
    "@kubernetes/client-node": "^0.21.0",
    "cloudflare": "^3.0.0"
  },
  "devDependencies": {
    "@testcontainers/mysql": "^10.0.0",
    "@testcontainers/postgresql": "^10.0.0"
  }
}
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + 任意基礎設施技術
