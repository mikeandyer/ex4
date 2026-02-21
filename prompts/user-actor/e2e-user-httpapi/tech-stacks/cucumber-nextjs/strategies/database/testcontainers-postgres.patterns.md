# DatabaseStrategy: testcontainers-postgres

**策略名稱**：`testcontainers-postgres`（預設）
**軸**：DatabaseStrategy（軸一）
**使用場景**：本機開發、CI/CD — 每次測試啟動全新的 PostgreSQL Docker 容器

---

## TOML 設定

```toml
[database.testcontainers-postgres]
postgres_image = "postgres:15"              # PostgreSQL Docker 映像檔
```

## 環境變數覆蓋

| 環境變數 | 說明 |
|---------|------|
| `POSTGRES_IMAGE` | 覆蓋 Docker 映像檔版本 |

## 前置條件

- Docker Engine 已安裝並執行中
- npm 套件：`testcontainers`、`@testcontainers/postgresql`

## 參考實作

**檔案路徑**：`specs/features/support/database/testcontainers-postgres-strategy.ts`

```typescript
import { DatabaseStrategy } from './database-strategy';
import { PostgreSqlContainer, StartedPostgreSqlContainer } from '@testcontainers/postgresql';
import { PrismaClient } from '@generated/prisma';
import { PrismaPg } from '@prisma/adapter-pg';
import pg from 'pg';
import { execSync } from 'child_process';
import { config } from '../config';

/** 本策略的 TOML 選項型別（對應 [database.testcontainers-postgres] 子表） */
interface TestcontainersPostgresOptions {
  postgres_image?: string;
}

export class TestcontainersPostgresStrategy implements DatabaseStrategy {
  private container!: StartedPostgreSqlContainer;
  private pool!: pg.Pool;
  private prisma!: PrismaClient;

  private get options(): TestcontainersPostgresOptions {
    return config.database.options as TestcontainersPostgresOptions;
  }

  async start(): Promise<void> {
    const image = process.env.POSTGRES_IMAGE ?? this.options.postgres_image ?? 'postgres:15';
    this.container = await new PostgreSqlContainer(image).start();
    const databaseUrl = this.container.getConnectionUri();
    process.env.DATABASE_URL = databaseUrl;

    execSync('npx prisma migrate deploy', {
      cwd: config.paths.nextjsRoot,
      env: { ...process.env, DATABASE_URL: databaseUrl },
    });

    this.pool = new pg.Pool({ connectionString: databaseUrl });
    const adapter = new PrismaPg(this.pool);
    this.prisma = new PrismaClient({ adapter });
  }

  getClient(): PrismaClient {
    return this.prisma;
  }

  async truncate(): Promise<void> {
    const tables = await this.prisma.$queryRaw<{ tablename: string }[]>`
      SELECT tablename FROM pg_tables WHERE schemaname = 'public'
    `;
    for (const { tablename } of tables) {
      if (tablename !== '_prisma_migrations') {
        await this.prisma.$executeRawUnsafe(
          `TRUNCATE TABLE "${tablename}" CASCADE`,
        );
      }
    }
  }

  async stop(): Promise<void> {
    await this.prisma?.$disconnect();
    await this.pool?.end();
    await this.container?.stop();
  }
}
```

## Registry 註冊

```typescript
// resolve-database-strategy.ts
'testcontainers-postgres': () => new TestcontainersPostgresStrategy(),
```

## 使用方式

```bash
# 預設（不需指定）
npx cucumber-js

# 明確指定
DATABASE_STRATEGY=testcontainers-postgres npx cucumber-js
```
