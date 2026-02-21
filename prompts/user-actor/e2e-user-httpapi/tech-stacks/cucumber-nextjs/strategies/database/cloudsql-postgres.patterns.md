# DatabaseStrategy: cloudsql-postgres

**策略名稱**：`cloudsql-postgres`
**軸**：DatabaseStrategy（軸一）
**使用場景**：連接 Google Cloud SQL 託管的 PostgreSQL 實例（Staging / Production 環境驗證）

---

## TOML 設定

```toml
[database.cloudsql-postgres]
database_url   = ""                         # Cloud SQL 連線 URL（環境變數：DATABASE_URL）
run_migrations = true                       # 是否在 start() 執行 prisma migrate deploy
```

## 環境變數覆蓋

| 環境變數 | 說明 |
|---------|------|
| `DATABASE_URL` | Cloud SQL 連線 URL（必要） |

## 前置條件

- Cloud SQL 實例已建立且可存取（直接 IP 或透過 Cloud SQL Auth Proxy）
- `DATABASE_URL` 已設定（環境變數或 TOML）

## 參考實作

**檔案路徑**：`specs/features/support/database/cloudsql-postgres-strategy.ts`

```typescript
import { DatabaseStrategy } from './database-strategy';
import { PrismaClient } from '@generated/prisma';
import { PrismaPg } from '@prisma/adapter-pg';
import pg from 'pg';
import { execSync } from 'child_process';
import { config } from '../config';

/** 本策略的 TOML 選項型別（對應 [database.cloudsql-postgres] 子表） */
interface CloudSqlPostgresOptions {
  database_url?: string;
  run_migrations?: boolean;
}

export class CloudSqlPostgresStrategy implements DatabaseStrategy {
  private pool!: pg.Pool;
  private prisma!: PrismaClient;

  private get options(): CloudSqlPostgresOptions {
    return config.database.options as CloudSqlPostgresOptions;
  }

  async start(): Promise<void> {
    const databaseUrl = process.env.DATABASE_URL ?? this.options.database_url ?? '';

    if (!databaseUrl) {
      throw new Error(
        'Cloud SQL 連線 URL 未設定。請設定環境變數 DATABASE_URL 或在 test-config.toml 的 [database.cloudsql-postgres] 設定 database_url。',
      );
    }

    process.env.DATABASE_URL = databaseUrl;

    const runMigrations = this.options.run_migrations ?? true;
    if (runMigrations) {
      execSync('npx prisma migrate deploy', {
        cwd: config.paths.nextjsRoot,
        env: { ...process.env, DATABASE_URL: databaseUrl },
      });
    }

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
    // Cloud SQL 為託管服務，只需中斷連線，不需停止實例
    await this.prisma?.$disconnect();
    await this.pool?.end();
  }
}
```

## Registry 註冊

```typescript
// resolve-database-strategy.ts
'cloudsql-postgres': () => new CloudSqlPostgresStrategy(),
```

## 使用方式

```bash
DATABASE_STRATEGY=cloudsql-postgres DATABASE_URL=postgresql://user:pass@34.xx.xx.xx:5432/testdb npx cucumber-js
```
