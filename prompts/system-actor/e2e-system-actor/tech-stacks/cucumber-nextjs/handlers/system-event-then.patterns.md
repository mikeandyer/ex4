# Event-Then-Handler Patterns (TypeScript cucumber-js)

## Pattern Examples (TypeScript cucumber-js)

### Pattern 1: 驗證事件觸發（DataTable）

```gherkin
And 應觸發 DeploymentCompleted 事件：
  | field                 | value       |
  | websiteId             | WEB-001     |
  | wordpressUrl          | (已設定)    |
  | wpAdminUrl            | (已設定)    |
  | wpAdminUser           | (已設定)    |
  | wpAdminPassword       | (已設定)    |
  | deploymentCompletedAt | (已設定)    |
```

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('應觸發 {word} 事件：', async function (this: CustomWorld, eventType: string, table: DataTable) {
  // 篩選指定類型的事件
  const events = this.domainEvents.filter((e) => e.type === eventType);

  assert.ok(
    events.length >= 1,
    `預期至少 1 個 ${eventType} 事件，但找到 ${events.length} 個。` +
    `已收集的事件：${JSON.stringify(this.domainEvents.map((e) => e.type))}`,
  );

  const event = events[events.length - 1]; // 取最近一個

  // 逐欄位驗證
  const rows = table.hashes();
  for (const row of rows) {
    const field = row['field'];
    const expectedValue = row['value'];

    const actualValue = (event as Record<string, unknown>)[field];

    if (expectedValue === '(已設定)') {
      // 存在性檢查
      assert.ok(
        actualValue != null,
        `事件 ${eventType} 的欄位 ${field} 預期已設定，但為 null/undefined`,
      );
    } else {
      // 精確值匹配
      assert.strictEqual(
        String(actualValue),
        expectedValue,
        `事件 ${eventType} 的欄位 ${field} 預期 ${expectedValue}，實際 ${actualValue}`,
      );
    }
  }
});
```

### Pattern 2: 驗證事件未觸發

```gherkin
And 不應觸發任何事件
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('不應觸發任何事件', async function (this: CustomWorld) {
  assert.strictEqual(
    this.domainEvents.length,
    0,
    `預期無事件，但收到 ${this.domainEvents.length} 個事件：` +
    `${JSON.stringify(this.domainEvents.map((e) => e.type))}`,
  );
});
```

---

## EventCollector Interface

```typescript
// app/ports/event-collector.ts

export interface DomainEvent {
  type: string;
  [key: string]: unknown;
}

export interface EventCollector {
  emit(event: DomainEvent): void;
  getEvents(): DomainEvent[];
  clear(): void;
}
```

---

## InMemoryEventCollector（測試用）

```typescript
// ${HELPERS_DIR}/in-memory-event-collector.ts

import { DomainEvent, EventCollector } from '@/app/ports/event-collector';

export class InMemoryEventCollector implements EventCollector {
  private events: DomainEvent[] = [];

  emit(event: DomainEvent): void {
    this.events.push(event);
  }

  getEvents(): DomainEvent[] {
    return this.events;
  }

  clear(): void {
    this.events.length = 0;
  }
}
```

---

## DomainEvent 用法

TypeScript 的 `DomainEvent` 使用 index signature `[key: string]: unknown`，
Feature File 中的欄位名稱（camelCase）可以直接對應到事件的動態欄位：

```typescript
const event: DomainEvent = {
  type: 'DeploymentCompleted',
  websiteId: 'WEB-001',
  wordpressUrl: 'https://...',
  wpAdminUrl: 'https://...',
  wpAdminUser: 'admin',
  wpAdminPassword: 'xxx',
  deploymentCompletedAt: new Date(),
};

// 直接存取
event.websiteId;     // 'WEB-001'
event.wordpressUrl;  // 'https://...'
```

---

## Domain Service 使用 EventCollector

```typescript
// ${SRC_DIR}/services/configure-dns-service.ts

import { DomainEvent } from '@/app/ports/event-collector';

export class ConfigureDNSService {
  constructor(
    // ...
    private readonly eventCollector: EventCollector,
  ) {}

  async execute(command: ConfigureDNSCommand): Promise<void> {
    // ... 執行 DNS 設定 ...

    // 發送事件
    this.eventCollector.emit({
      type: 'DeploymentCompleted',
      websiteId: command.websiteId,
      wordpressUrl,
      wpAdminUrl,
      wpAdminUser,
      wpAdminPassword,
      deploymentCompletedAt: new Date(),
    });
  }
}
```

---

## hooks.ts Integration

```typescript
// ${FEATURE_DIR}/support/hooks.ts

import { Before, After } from '@cucumber/cucumber';
import { InMemoryEventCollector } from '../helpers/in-memory-event-collector';
import { CustomWorld } from './world';

Before(async function (this: CustomWorld) {
  // 初始化事件收集器
  this.eventCollector = new InMemoryEventCollector();
  this.domainEvents = this.eventCollector.getEvents();

  // 注入到 Services ...
});

After(async function (this: CustomWorld) {
  // 清空事件
  this.eventCollector.clear();
});
```

**注意**：由於 `this.domainEvents` 是 array 的引用，Service emit 的事件會自動出現在 `this.domainEvents` 中，不需要額外同步。

---

## Critical Rules Code Examples

### R1: 事件透過 EventCollector 收集

```typescript
// ✅ 正確：從 this.domainEvents 取得
const events = this.domainEvents.filter((e) => e.type === 'DeploymentCompleted');

// ❌ 錯誤：從資料庫查詢
const events = await this.prisma.domainEvent.findMany({ where: { type: 'DeploymentCompleted' } });
```

### R2: 依事件類型篩選

```typescript
// ✅ 正確：依類型篩選
const events = this.domainEvents.filter((e) => e.type === eventType);
```

### R3: `(已設定)` 表示 NOT NULL

```typescript
if (expectedValue === '(已設定)') {
  assert.ok(actualValue != null);
}
```

### R4: 精確值使用字串比較

```typescript
assert.strictEqual(String(actualValue), expectedValue);
```

### R5: Assert 訊息包含事件資訊

```typescript
// ✅ 正確：清晰的訊息
assert.ok(
  events.length >= 1,
  `預期 ${eventType} 事件，但找到 ${events.length} 個。` +
  `已收集：${JSON.stringify(this.domainEvents.map((e) => e.type))}`,
);
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── event-then/
    └── deployment-completed.ts    # Then('應觸發 DeploymentCompleted 事件：')

${HELPERS_DIR}/
└── in-memory-event-collector.ts   # InMemoryEventCollector

# 放置位置見 ${ARCHITECTURE_PATH}
app/ports/
└── event-collector.ts             # EventCollector Interface + DomainEvent
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
