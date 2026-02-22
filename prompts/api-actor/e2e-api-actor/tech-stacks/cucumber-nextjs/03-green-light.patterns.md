# 03 - Green Light: Code Patterns (Cucumber-js + Next.js)

## Tech Stack

- TypeScript + Cucumber-js + Next.js (App Router) + Prisma

## cucumber-js 測試執行指令

```bash
# 1. 開發階段：執行特定 Feature 檔案（快速迭代）
npx cucumber-js ${FEATURE_DIR}/create-website.feature

# 2. 開發階段：執行特定 Scenario（最快）
npx cucumber-js ${FEATURE_DIR}/create-website.feature --name "成功建立網站"

# 3. 完成階段：執行所有已完成紅燈的測試（總回歸測試）
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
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

## Next.js API Route 實作範例

### HTTP 404 修復 — 創建 API Route

```typescript
// src/app/api/v1/websites/route.ts
import { NextResponse } from 'next/server';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export async function POST(request: Request) {
  const body = await request.json();
  const { name } = body;

  // TODO: 實作業務邏輯
  const website = await prisma.website.create({
    data: { id: crypto.randomUUID(), name, status: 'ACTIVE' },
  });

  return NextResponse.json(website, { status: 201 });
}

export async function GET() {
  const websites = await prisma.website.findMany();
  return NextResponse.json(websites);
}
```

### 動態路由

```typescript
// src/app/api/v1/websites/[id]/route.ts
import { NextResponse } from 'next/server';

export async function GET(
  request: Request,
  { params }: { params: { id: string } },
) {
  const { id } = params;
  // ...
  return NextResponse.json(website);
}

export async function DELETE(
  request: Request,
  { params }: { params: { id: string } },
) {
  const { id } = params;
  // ...
  return NextResponse.json({ success: true });
}
```

---

## JWT / 認證模式

### HTTP 401 修復

```typescript
// src/lib/auth.ts
import { NextRequest } from 'next/server';

export function getCurrentUserId(request: NextRequest): string {
  const authHeader = request.headers.get('authorization');
  if (!authHeader?.startsWith('Bearer ')) {
    throw new Error('Unauthorized');
  }
  const token = authHeader.slice(7);
  // 驗證 JWT Token 並返回 user_id
  // 確認 JWT 密鑰與測試用的 JwtHelper 一致
  return decodeToken(token).userId;
}
```

---

## 最小增量開發範例

```typescript
// ❌ 做太多了（測試沒要求）
export async function POST(request: Request) {
  await validateRateLimit();       // 沒測試
  await sendNotification();        // 沒測試
  await logAuditTrail();          // 沒測試
  return createWebsite(request);
}

// ✅ 剛好夠（只實作測試要求的）
export async function POST(request: Request) {
  return createWebsite(request);
}
```

---

## Prisma 異常處理

```typescript
import { PrismaClientKnownRequestError } from '@prisma/client/runtime/library';

try {
  await prisma.website.create({ data: { ... } });
} catch (error) {
  if (error instanceof PrismaClientKnownRequestError) {
    if (error.code === 'P2002') {
      return NextResponse.json(
        { error: { code: 'DUPLICATE', message: 'Website already exists' } },
        { status: 409 },
      );
    }
  }
  throw error;
}
```

---

## Trial-and-Error 範例流程

```
開發階段（快速迭代）：
→ npx cucumber-js ${FEATURE_DIR}/create-website.feature
  FAILED: AssertionError: 預期成功（2XX），實際 404

→ 建立 API Route（src/app/api/v1/websites/route.ts）
→ npx cucumber-js ${FEATURE_DIR}/create-website.feature
  FAILED: AssertionError: 預期成功（2XX），實際 500

→ 修正 Service 邏輯
→ npx cucumber-js ${FEATURE_DIR}/create-website.feature
  FAILED: AssertionError: 預期 status ACTIVE，實際 null

→ 補充 website.status 設定邏輯
→ npx cucumber-js ${FEATURE_DIR}/create-website.feature
  PASSED ✅（特定測試通過）

完成驗證（回歸測試）：
→ npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
  4 features passed, 20 scenarios passed ✅（所有測試通過，真正完成！）
```

---

## api.yml x Step Definition 對齊檢查

```
### Endpoint: {METHOD} {path}

| 檢查項目 | api.yml | Step Definition | 狀態 |
|----------|---------|-----------------|------|
| Path     | {path}  | {path}          | ✅/❌ |
| Method   | {method}| {method}        | ✅/❌ |
| Request  | {schema}| {json}          | ✅/❌ |
| Response | {schema}| {access}        | ✅/❌ |

Error Messages 對齊：
| Scenario | api.yml status | api.yml message | Step expects | 狀態 |
|----------|---------------|-----------------|-------------|------|
| {name}   | {code}        | {message}       | {message}   | ✅/❌ |
```

---

**適用框架**：TypeScript + Cucumber-js + Prisma + Next.js (App Router)
