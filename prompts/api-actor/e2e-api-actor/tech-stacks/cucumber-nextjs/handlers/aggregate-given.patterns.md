# Aggregate-Given-Handler Patterns (TypeScript + Cucumber-js + Prisma)

> 本檔案包含 Aggregate-Given-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/Aggregate-Given-Handler.core.md`

---

## Import Patterns

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';  // tsconfig path alias: @support/* → specs/features/support/*
```

---

## Pattern Examples

### Pattern 1: 建立用戶（DataTable）

```gherkin
Given 系統中有以下用戶：
  | userId | name  | email           |
  | 1      | Alice | alice@test.com  |
  | 2      | Bob   | bob@test.com    |
```

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下用戶：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    await this.prisma.user.upsert({
      where: { id: row['userId'] },
      update: {},
      create: {
        id: row['userId'],
        name: row['name'],
        email: row['email'],
      },
    });

    // 儲存 ID 到 World（用名稱作為 key）
    this.ids.set(row['name'], row['userId']);
  }
});
```

### Pattern 2: 建立網站（DataTable）

```gherkin
Given 系統中有以下網站：
  | websiteId | name    | status |
  | WEB-001   | My Blog | ACTIVE |
```

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下網站：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    await this.prisma.website.upsert({
      where: { id: row['websiteId'] },
      update: {},
      create: {
        id: row['websiteId'],
        name: row['name'],
        status: row['status'],
      },
    });

    this.ids.set(row['websiteId'], row['websiteId']);
  }
});
```

### Pattern 3: 建立關聯資料

```gherkin
Given 用戶 "Alice" 擁有以下網站：
  | websiteId | name    |
  | WEB-001   | My Blog |
```

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 擁有以下網站：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID，請先建立用戶`);

  const rows = table.hashes();
  for (const row of rows) {
    await this.prisma.website.upsert({
      where: { id: row['websiteId'] },
      update: {},
      create: {
        id: row['websiteId'],
        name: row['name'],
        status: 'ACTIVE',
        ownerId: userId,
      },
    });

    this.ids.set(row['websiteId'], row['websiteId']);
  }
});
```

---

## World 物件用法

| 物件 | 用途 | 範例 |
|---|---|---|
| `this.prisma` | 取得 Prisma Client | `await this.prisma.user.create(...)` |
| `table.hashes()` | 讀取 Gherkin DataTable | `const rows = table.hashes()` |
| `this.ids` | 儲存 Aggregate ID | `this.ids.set('Alice', user.id)` |

---

## Critical Rules（程式碼範例）

### R2: 使用 Prisma Client

```typescript
// ✅ 正確：使用 Prisma
await this.prisma.user.create({
  data: { id: '1', name: 'Alice', email: 'alice@test.com' },
});

// ❌ 錯誤：使用原始物件
const user = { id: '1', name: 'Alice', email: 'alice@test.com' };
```

### R4: 中文狀態映射到英文 enum

```typescript
// ✅ status: 'ACTIVE'
// ❌ status: '啟用中'
```

### R5: 儲存 ID 到 this.ids

```typescript
// ✅ 正確：儲存到 this.ids
this.ids.set('Alice', user.id);

// ❌ 錯誤：沒有儲存
await this.prisma.user.create({ data: { ... } });
```

### R7: 使用 upsert

```typescript
// ✅ 正確：使用 upsert
await this.prisma.user.upsert({
  where: { id: userId },
  update: {},
  create: { id: userId, name, email },
});
```

### R9: 檢查依賴的 ID 是否存在

```typescript
// ✅ 正確：檢查依賴是否存在
const userId = this.ids.get(userName);
if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID，請先建立用戶`);
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── aggregate-given/
    ├── user.ts
    ├── website.ts
    └── domain.ts
```

---

**適用框架**：TypeScript + Cucumber-js + Prisma + Next.js (App Router)
