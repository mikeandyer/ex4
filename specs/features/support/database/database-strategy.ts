/**
 * DatabaseStrategy 介面 — 資料庫基礎設施的抽象層。
 *
 * 遵循開放封閉原則（OCP）：
 * hooks.ts 只依賴這個介面，不依賴任何具體實作。
 * 新增資料庫策略（如 Docker Compose + MySQL、Kubernetes）只需：
 *   1. 建立新的 class implements DatabaseStrategy
 *   2. 在 resolve-database-strategy.ts 的 registry 新增一行
 *   hooks.ts 零修改。
 *
 * 對應 ex3 Python 版本的 AdapterStrategy 介面。
 */

import { PrismaClient } from '@generated/prisma';

export interface DatabaseStrategy {
  /**
   * 啟動資料庫基礎設施並執行 migrations。
   * 對應 Behave environment.py 的 before_all() 中：
   *   - 啟動 PostgreSQL 容器
   *   - create_engine()
   *   - alembic upgrade head
   *   - sessionmaker()
   */
  start(): Promise<void>;

  /**
   * 取得 Prisma Client 實例（供 World 使用）。
   * 對應 environment.py 的 _SessionLocal()（建立 DB Session）。
   */
  getClient(): PrismaClient;

  /**
   * 清空所有資料表（每個 Scenario 結束後呼叫）。
   * 對應 environment.py 的 after_scenario() 中的 TRUNCATE TABLE 迴圈。
   */
  truncate(): Promise<void>;

  /**
   * 關閉資料庫連線並停止基礎設施。
   * 對應 environment.py 的 after_all() 中：
   *   - engine.dispose()
   *   - container.stop()
   */
  stop(): Promise<void>;
}
