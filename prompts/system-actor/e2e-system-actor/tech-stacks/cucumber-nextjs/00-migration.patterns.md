# 00 - Database Migration Analysis: Code Patterns

## Prisma 指令

```bash
# 檢查現有 migration
ls prisma/migrations/

# 根據 schema 變更產生 migration
npx prisma migrate dev --name "{description}"

# 套用所有 migration（CI/CD 環境）
npx prisma migrate deploy

# 重新產生 Prisma Client
npx prisma generate
```

**Migration 執行順序**：
```bash
# 1. 確保現有 migration 已套用
npx prisma migrate deploy

# 2. 修改 prisma/schema.prisma

# 3. 產生新的 migration
npx prisma migrate dev --name "{description}"

# 4. 確認 Prisma Client 已更新
npx prisma generate
```

---

## Docker Compose PostgreSQL 啟動

```bash
# 啟動資料庫
docker-compose up -d

# 等待就緒後執行 Prisma Migrate
npx prisma migrate deploy
```

---

## Testcontainers 資料庫設定

在 cucumber-js 的 `support/world.ts` 或 `support/hooks.ts` 中使用 Testcontainers 啟動 PostgreSQL：

```typescript
// ${FEATURE_DIR}/support/hooks.ts

import { BeforeAll, AfterAll } from '@cucumber/cucumber';
import { PostgreSqlContainer, StartedPostgreSqlContainer } from '@testcontainers/postgresql';
import { PrismaClient } from '@prisma/client';
import { execSync } from 'child_process';

let container: StartedPostgreSqlContainer;
let prisma: PrismaClient;

BeforeAll(async function () {
  container = await new PostgreSqlContainer('postgres:15').start();

  const databaseUrl = container.getConnectionUri();
  process.env.DATABASE_URL = databaseUrl;

  // 套用所有 migration
  execSync('npx prisma migrate deploy', {
    env: { ...process.env, DATABASE_URL: databaseUrl },
  });

  prisma = new PrismaClient({
    datasources: { db: { url: databaseUrl } },
  });
});

AfterAll(async function () {
  await prisma.$disconnect();
  await container.stop();
});
```

---

## ORM 型別映射表（DBML → Prisma Schema）

| DBML 型別 | Prisma 型別 | 範例 |
|-----------|------------|------|
| integer | Int | `id Int` |
| varchar | String | `name String @db.VarChar(255)` |
| text | String | `content String` |
| timestamp | DateTime | `createdAt DateTime` |
| boolean | Boolean | `active Boolean` |
| float | Float | `score Float` |
| decimal | Decimal | `price Decimal @db.Decimal(10, 2)` |
| uuid | String | `id String @db.Uuid` 或 `id String @default(uuid())` |

---

## ORM 約束語法

| DBML 約束 | Prisma 語法 |
|-----------|------------|
| not null | 預設即為 not null（nullable 用 `?` 標記） |
| default | `@default(value)` |
| unique | `@unique` 或 `@@unique([field1, field2])` |
| primary key | `@id` |
| ref: > table.column | `relation` + `@relation(fields: [...], references: [...])` |
| indexes | `@@index([field])` |

---

## Prisma Model 目錄

Prisma Model 統一定義在 `prisma/schema.prisma`：

```prisma
// prisma/schema.prisma

generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model Website {
  id            String   @id
  name          String
  industry      String?
  status        String
  subdomain     String?
  createdAt     DateTime @default(now())
  updatedAt     DateTime @updatedAt
}
```

Repository 類別放在 `app/repositories/` 目錄（見 ${ARCHITECTURE_PATH}）：

```
# 放置位置見 ${ARCHITECTURE_PATH}
app/repositories/
├── website-repository.ts
├── deployment-repository.ts
└── deployment-log-repository.ts
```

---

## Migration 檔案命名

- **存放位置**：`prisma/migrations/`
- **檔名格式**：`{timestamp}_{description}/migration.sql`（由 Prisma 自動產生）
- **範例**：`20250201120000_create_deployments_table/migration.sql`

---

## cucumber-js 測試指令

```bash
# 執行所有測試
npx cucumber-js

# 執行特定 feature
npx cucumber-js ${FEATURE_DIR}/xxx.feature

# 排除 @ignore 標籤
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

---

## 決策模板（含 Prisma 指令）

```
【若為 GO】下一步行動：

1. 執行 Prisma Migration（如需要）
   ```bash
   npx prisma migrate dev --name "{description}"
   npx prisma generate
   ```

2. 進入測試階段
   → 01-Feature-to-Step-Definition-Template.md
```

---

## Prisma Model 第二階段檢查範例

```
### Model: {model_name}
檔案：prisma/schema.prisma

| DBML 欄位 | 型別 | 約束 | Prisma 狀態 |
|-----------|------|------|------------|
| {field1} | {type} | {constraints} | ✅/❌ |
```

型別對照：
- integer → `Int`
- varchar → `String @db.VarChar(...)`
- timestamp → `DateTime`
- not null → 預設（nullable 用 `?`）
- default → `@default(...)`
- unique → `@unique` 或 `@@unique`

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
