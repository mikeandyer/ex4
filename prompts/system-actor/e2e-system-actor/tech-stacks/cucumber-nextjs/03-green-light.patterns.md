# 03 - Green Light: Code Patterns

## cucumber-js 測試執行指令

```bash
# 1. 開發階段：執行特定 Feature 檔案（快速迭代）
npx cucumber-js ${FEATURE_DIR}/configure-dns.feature

# 2. 開發階段：執行特定 Scenario（最快）
npx cucumber-js ${FEATURE_DIR}/configure-dns.feature --name "設定 DNS 成功後記錄部署日誌"

# 3. 完成階段：執行目標 Feature 測試（綠燈完成）
npx cucumber-js ${TARGET_FEATURE_FILES}

# 4. （可選）總回歸測試，由使用者自行執行
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

### 紅燈確認指令

```bash
# 第零階段：執行所有非 @ignore 測試，確認 100% 失敗
npx cucumber-js ${FEATURE_DIR}/ --tags "not @ignore"
```

---

## ORM / DBML 對齊表（Prisma 型別名稱）

| DBML 型別 | Prisma 型別 |
|-----------|------------|
| integer | Int |
| varchar | String @db.VarChar(...) |
| text | String |
| timestamp | DateTime |
| boolean | Boolean |
| float | Float |
| decimal | Decimal |
| uuid | String @db.Uuid |

| DBML 約束 | Prisma 語法 |
|-----------|------------|
| not null | 預設（nullable 用 `?`） |
| default | `@default(...)` |
| unique | `@unique` 或 `@@unique([...])` |
| primary key | `@id` |
| ref: > table.column | `@relation(fields: [...], references: [...])` |

---

## TypeScript 實作範例

### Domain Service 實作（綠燈）

```typescript
// ${SRC_DIR}/services/configure-dns-service.ts

export class ConfigureDNSService {
  constructor(
    private readonly websiteRepo: WebsiteRepository,
    private readonly deploymentRepo: DeploymentRepository,
    private readonly deploymentLogRepo: DeploymentLogRepository,
    private readonly dnsPort: DNSPort,
    private readonly eventCollector: EventCollector,
  ) {}

  async execute(command: ConfigureDNSCommand): Promise<void> {
    // 1. 查詢 Website
    const website = await this.websiteRepo.findById(command.websiteId);

    // 2. 前置條件檢查
    if (website.status !== 'DEPLOYING') {
      throw new Error('Website 狀態必須為 DEPLOYING');
    }

    // 3. 執行 DNS 設定
    await this.dnsPort.createRecord(website.subdomain!, /* ... */);

    // 4. 更新狀態
    website.status = 'ACTIVE';
    await this.websiteRepo.save(website);

    // 5. 記錄日誌
    await this.deploymentLogRepo.save(/* ... */);

    // 6. 發送事件
    this.eventCollector.emit({
      type: 'DeploymentCompleted',
      websiteId: command.websiteId,
      // ...
    });
  }
}
```

### 最小增量原則範例

```typescript
// ❌ 做太多了（測試沒要求）
class ConfigureDNSService {
  async execute(command: ConfigureDNSCommand): Promise<void> {
    await this.validateRateLimit();     // 沒測試
    await this.sendNotification();      // 沒測試
    await this.logAuditTrail();         // 沒測試
    await this.configureDns(command);
  }
}

// ✅ 剛好夠（只實作測試要求的）
class ConfigureDNSService {
  async execute(command: ConfigureDNSCommand): Promise<void> {
    await this.configureDns(command);
  }
}
```

---

## Prisma 異常處理

### PrismaClientKnownRequestError

```typescript
import { PrismaClientKnownRequestError } from '@prisma/client/runtime/library';

try {
  await this.prisma.website.create({ data: { ... } });
} catch (error) {
  if (error instanceof PrismaClientKnownRequestError) {
    if (error.code === 'P2002') {
      // Unique constraint violation
      throw new Error('Website already exists');
    }
  }
  throw error;
}
```

### Transaction 操作

```typescript
// 使用 Prisma interactive transaction
await this.prisma.$transaction(async (tx) => {
  await tx.website.update({ where: { id: websiteId }, data: { status: 'ACTIVE' } });
  await tx.deploymentLog.create({ data: { ... } });
});
```

---

## cucumber-js Tag 過濾模式

```bash
# 排除 @ignore 標籤的測試
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"

# 只執行特定標籤
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "@smoke"

# 組合標籤
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore and @dns"
```

---

## Trial-and-Error 範例流程

```
開發階段（快速迭代）：
→ npx cucumber-js ${FEATURE_DIR}/configure-dns.feature
  FAILED: Error: Not yet implemented

→ 實作 ConfigureDNSService.execute() 基本邏輯
→ npx cucumber-js ${FEATURE_DIR}/configure-dns.feature
  FAILED: AssertionError: 預期 status 為 ACTIVE，實際為 DEPLOYING

→ 補充 website.status 更新邏輯
→ npx cucumber-js ${FEATURE_DIR}/configure-dns.feature
  FAILED: AssertionError: 預期至少 1 個 DeploymentCompleted 事件

→ 補充 eventCollector.emit() 邏輯
→ npx cucumber-js ${FEATURE_DIR}/configure-dns.feature
  PASSED ✅（特定測試通過）

完成驗證（目標 Feature）：
→ npx cucumber-js ${TARGET_FEATURE_FILES}
  11 features passed, 50 scenarios passed ✅（目標 Feature 通過，綠燈完成！）

（可選）總回歸測試，由使用者自行執行：
→ npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
