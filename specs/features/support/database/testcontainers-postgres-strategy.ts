/**
 * TestcontainersPostgresStrategy — 使用 Testcontainers + PostgreSQL 的具體策略。
 *
 * 生命週期：
 *   start()    → 啟動 PostgreSQL Docker 容器 → 執行 Prisma Migrate → 建立 PrismaClient
 *   getClient() → 回傳 PrismaClient 實例
 *   truncate() → TRUNCATE 所有資料表（跳過 _prisma_migrations）
 *   stop()     → 中斷 Prisma 連線 → 停止 Docker 容器
 *
 * 對應 ex3 Python 版本中 environment.py 直接使用 Testcontainers + SQLAlchemy 的邏輯。
 */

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
    // ── 步驟 1：啟動 PostgreSQL Docker 容器 ──
    // 對應 ex3: _postgres_container = PostgresContainer(...).start()
    const image = process.env.POSTGRES_IMAGE ?? this.options.postgres_image ?? 'postgres:15';
    this.container = await new PostgreSqlContainer(image).start();
    const databaseUrl = this.container.getConnectionUri();
    process.env.DATABASE_URL = databaseUrl;

    // ── 步驟 2：執行 Prisma Migrations ──
    // 對應 ex3: alembic command.upgrade(alembic_cfg, "head")
    execSync('npx prisma migrate deploy', {
      cwd: config.paths.nextjsRoot,
      env: { ...process.env, DATABASE_URL: databaseUrl },
    });

    // ── 步驟 3：建立 PrismaClient ──
    // Prisma 7.x (prisma-client generator) 需要 driver adapter
    this.pool = new pg.Pool({ connectionString: databaseUrl });
    const adapter = new PrismaPg(this.pool);
    this.prisma = new PrismaClient({ adapter });
  }

  getClient(): PrismaClient {
    return this.prisma;
  }

  async truncate(): Promise<void> {
    // 對應 ex3: inspector.get_table_names() + TRUNCATE TABLE 迴圈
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
    // 對應 ex3: _engine.dispose() + _postgres_container.stop()
    await this.prisma?.$disconnect();
    await this.pool?.end();
    await this.container?.stop();
  }
}
