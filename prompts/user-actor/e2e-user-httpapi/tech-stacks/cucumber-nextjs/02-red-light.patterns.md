# 02 - Red Light: Code Patterns (Cucumber-js + Next.js)

## Tech Stack

- TypeScript + Cucumber-js + Next.js (App Router) + Prisma

## 測試執行指令

```bash
$ npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

## 預期紅燈輸出

```bash
$ npx cucumber-js ${FEATURE_DIR}/create-website.feature

Feature: 建立網站
  Rule: 名稱不可為空
    Scenario: 成功建立網站
      Given 用戶 "Alice" 已登入                              ✓
      When 用戶 "Alice" 建立網站，名稱為 "My Blog"           ✗ (AssertionError)
        AssertionError: 預期成功（2XX），實際 404

0 scenarios passed, N failed
```

## API JSON 欄位命名

```typescript
// ✅ 正確：camelCase（Next.js / TypeScript 慣例）
const body = { siteName: 'My Blog', industryTheme: 'TECHNOLOGY' };
const data = await response.json();
assert.strictEqual(data.userId, 'Alice');

// ❌ 錯誤：snake_case
const body = { site_name: 'My Blog', industry_theme: 'TECHNOLOGY' };
```

## API 呼叫對齊 api.yml

```typescript
// ✅ 正確：對齊 api.yml
// api.yml 定義 POST /v1/websites
const response = await fetch(`${this.baseUrl}/v1/websites`, {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${token}`,
  },
  body: JSON.stringify({ name: siteName }),
});

// ❌ 錯誤：endpoint 與 api.yml 不一致
const response = await fetch(`${this.baseUrl}/api/websites/create`, { ... });
```

## Step Definition 完整範例

### When + Command（完整 HTTP 呼叫）

```typescript
// ${STEP_DEFINITIONS_DIR}/commands/create-website.ts

import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('用戶 {string} 建立網站，名稱為 {string}', async function (this: CustomWorld, userName: string, siteName: string) {
  // 1. 從 this.ids 取得 user_id
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID，請先建立用戶`);

  // 2. 產生 JWT Token
  const token = this.jwtHelper.generateToken(userId);

  // 3. 構建 Request Body（camelCase）
  const requestBody = { name: siteName };

  // 4. 執行 HTTP 請求
  const response = await fetch(`${this.baseUrl}/v1/websites`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(requestBody),
  });

  // 5. 儲存結果（不驗證）
  this.lastResponse = response;
});
```

## Next.js API Route 存根（紅燈階段）

```typescript
// src/app/api/v1/websites/route.ts

import { NextResponse } from 'next/server';

export async function POST(request: Request) {
  // TODO: 尚未實作
  return NextResponse.json({ error: 'Not implemented' }, { status: 501 });
}

export async function GET(request: Request) {
  // TODO: 尚未實作
  return NextResponse.json({ error: 'Not implemented' }, { status: 501 });
}
```

## World 依賴取得

```typescript
// ✅ 正確：從 this (World) 取得
When('...', async function (this: CustomWorld, ...) {
  const prisma = this.prisma;
  const jwtHelper = this.jwtHelper;
});

// ❌ 錯誤：自己建立實例
When('...', async function (this: CustomWorld, ...) {
  const prisma = new PrismaClient(); // 錯誤！
});
```

## World 跨步驟傳遞資料

```typescript
// Given
this.ids.set(userName, userId);

// When
const userId = this.ids.get(userName);
const token = this.jwtHelper.generateToken(userId!);
const response = await fetch(`${this.baseUrl}/v1/websites`, { ... });
this.lastResponse = response;

// Then
assert.ok(
  [200, 201, 204].includes(this.lastResponse!.status),
  `預期成功（2XX），實際 ${this.lastResponse!.status}`,
);
```

## Hooks 更新（紅燈階段）

```typescript
// ${ALL_FEATURES_DIR}/support/hooks.ts

import { BeforeAll, Before, After, AfterAll } from '@cucumber/cucumber';
import { PostgreSqlContainer, StartedPostgreSqlContainer } from '@testcontainers/postgresql';
import { PrismaClient } from '@prisma/client';
import { execSync } from 'child_process';
import { CustomWorld } from './world';
import { JwtHelper } from '../helpers/jwt-helper';

let container: StartedPostgreSqlContainer;
let sharedPrisma: PrismaClient;

BeforeAll(async function () {
  container = await new PostgreSqlContainer('postgres:15').start();
  const databaseUrl = container.getConnectionUri();
  process.env.DATABASE_URL = databaseUrl;

  execSync('npx prisma migrate deploy', {
    env: { ...process.env, DATABASE_URL: databaseUrl },
  });

  sharedPrisma = new PrismaClient({
    datasources: { db: { url: databaseUrl } },
  });
});

Before(async function (this: CustomWorld) {
  this.prisma = sharedPrisma;
  this.jwtHelper = new JwtHelper();
  this.lastResponse = null;
  this.queryResult = null;
  this.ids = new Map();
  this.memo = new Map();
});

After(async function (this: CustomWorld) {
  // 清理資料庫（Scenario 隔離）
  // 使用 Prisma transaction 刪除測試資料
});

AfterAll(async function () {
  await sharedPrisma.$disconnect();
  await container.stop();
});
```

---

**適用框架**：TypeScript + Cucumber-js + Prisma + Next.js (App Router)
