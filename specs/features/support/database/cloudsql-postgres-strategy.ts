/**
 * CloudSqlPostgresStrategy — 連接到 Google Cloud SQL PostgreSQL 的具體策略。
 *
 * 生命週期：
 *   start()    → 連接到 Cloud SQL 實例 → 執行 Prisma Migrate → 建立 PrismaClient
 *   getClient() → 回傳 PrismaClient 實例
 *   truncate() → TRUNCATE 所有資料表（跳過 _prisma_migrations）
 *   stop()     → 中斷 Prisma 連線（Cloud SQL 為託管服務，不需停止實例）
 *
 * 使用方式：
 *   DATABASE_STRATEGY=cloudsql-postgres DATABASE_URL=postgresql://user:pass@host:5432/db npx cucumber-js
 *
 * 前置條件：
 *   - Cloud SQL 實例已建立且可存取（直接 IP 或透過 Cloud SQL Auth Proxy）
 *   - DATABASE_URL 環境變數已設定，或在 [database.cloudsql-postgres] 設定 database_url
 */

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
    // ── 步驟 1：取得 Cloud SQL 連線 URL ──
    const databaseUrl = process.env.DATABASE_URL ?? this.options.database_url ?? '';

    if (!databaseUrl) {
      throw new Error(
        'Cloud SQL 連線 URL 未設定。請設定環境變數 DATABASE_URL 或在 test-config.toml 的 [database.cloudsql-postgres] 設定 database_url。',
      );
    }

    process.env.DATABASE_URL = databaseUrl;

    // ── 步驟 2：執行 Prisma Migrations（可選） ──
    const runMigrations = this.options.run_migrations ?? true;
    if (runMigrations) {
      execSync('npx prisma migrate deploy', {
        cwd: config.paths.nextjsRoot,
        env: { ...process.env, DATABASE_URL: databaseUrl },
      });
    }

    // ── 步驟 3：建立 PrismaClient ──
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
