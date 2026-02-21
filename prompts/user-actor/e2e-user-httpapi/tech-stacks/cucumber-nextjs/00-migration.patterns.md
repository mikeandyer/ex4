# 00 - Database Migration Analysis: Code Patterns (Cucumber-js + Next.js)

## 專案初始化前置檢查

在執行任何 Prisma 指令之前，須先確認 Next.js 專案已正確建立。

**檢查步驟**：

```
1. 檢查 ${NEXTJS_ROOT}/ 目錄是否存在
2. 檢查 ${NEXTJS_ROOT}/package.json 是否存在
3. 檢查 ${NEXTJS_ROOT}/tsconfig.json 是否存在
4. 檢查 ${NEXTJS_ROOT}/node_modules/ 是否存在
```

**若專案尚未建立** → 停止 Migration 分析，依照 `architecture-decision.md` 中的「專案初始化」章節執行 `create-next-app`：

```bash
# 參照 architecture-decision.md 的標準選項
npx create-next-app@latest ${NEXTJS_ROOT} \
  --typescript \
  --eslint \
  --tailwind \
  --src-dir \
  --app \
  --turbopack \
  --import-alias "@/*"
```

**若專案已存在但缺少依賴** → 執行安裝：

```bash
cd ${NEXTJS_ROOT} && npm install
```

> 📎 完整架構決策與技術選型，參見同目錄下的 **architecture-decision.md**。

---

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

在 cucumber-js 的 `support/hooks.ts` 中使用 Testcontainers 啟動 PostgreSQL：

```typescript
// ${ALL_FEATURES_DIR}/support/hooks.ts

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

---

## Migration 檔案命名

- **存放位置**：`prisma/migrations/`
- **檔名格式**：`{timestamp}_{description}/migration.sql`（由 Prisma 自動產生）
- **範例**：`20250201120000_create_websites_table/migration.sql`

---

## cucumber-js 測試指令

```bash
# 執行所有測試
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"

# 執行特定 feature
npx cucumber-js ${FEATURE_DIR}/xxx.feature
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

**適用框架**：TypeScript + Cucumber-js + Prisma + Next.js (App Router)
