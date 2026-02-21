/**
 * Strategy Factory — 根據環境變數選擇 DatabaseStrategy 具體實作。
 *
 * 對應 ex3 Python 版本的 strategy_factory.py：
 *   resolve_adapter_strategy() 根據 ADAPTER_STRATEGY 環境變數選擇具體策略。
 *
 * 使用方式：
 *   DATABASE_STRATEGY=testcontainers-postgres npx cucumber-js  （預設）
 *   DATABASE_STRATEGY=docker-compose-mysql npx cucumber-js      （未來）
 *
 * 新增策略只需：
 *   1. 建立新的 class implements DatabaseStrategy
 *   2. 在下方 registry 新增一行
 *   hooks.ts 和其他檔案零修改。
 */

import { DatabaseStrategy } from './database-strategy';
import { TestcontainersPostgresStrategy } from './testcontainers-postgres-strategy';
import { CloudSqlPostgresStrategy } from './cloudsql-postgres-strategy';
import { config } from '../config';

/**
 * Strategy Registry — 策略名稱對應建構函式。
 * 新增策略時只需在此新增一行。
 */
const registry: Record<string, () => DatabaseStrategy> = {
  'testcontainers-postgres': () => new TestcontainersPostgresStrategy(),
  'cloudsql-postgres': () => new CloudSqlPostgresStrategy(),
};

export function resolveDatabaseStrategy(): DatabaseStrategy {
  const strategyName = config.database.strategy;

  const factory = registry[strategyName];
  if (!factory) {
    const available = Object.keys(registry).join(', ');
    throw new Error(
      `未知的 DATABASE_STRATEGY: "${strategyName}"。可用的策略：${available}`,
    );
  }

  return factory();
}
