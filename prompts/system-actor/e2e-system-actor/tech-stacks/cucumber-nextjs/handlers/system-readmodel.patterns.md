# System-ReadModel-Handler Patterns (TypeScript cucumber-js)

> 本檔案包含 System-ReadModel-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/System-ReadModel-Handler.core.md`

---

## Import Pattern

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';
```

## Result Access Pattern

```typescript
// ✅ 正確：從 this.lastResult 取得 Query Service 的回傳值
const result = this.lastResult;
assert.ok(result, '查詢結果不存在，操作可能已失敗');

// ❌ 錯誤：從資料庫查詢
const post = await this.prisma.post.findUnique({ where: { id: postId } });

// ❌ 錯誤：從 HTTP response 取得
const body = await response.json();
```

---

## Pattern Examples (TypeScript cucumber-js)

### Pattern 1: 驗證欄位存在

```gherkin
And 查詢結果應包含欄位 "title"
And 查詢結果應包含欄位 "uuid"
```

```typescript
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then('查詢結果應包含欄位 {string}', function (this: CustomWorld, fieldName: string) {
  const result = this.lastResult as Record<string, unknown>;
  assert.ok(result, '查詢結果不存在，操作可能已失敗');
  assert.ok(
    fieldName in result && result[fieldName] !== undefined,
    `查詢結果應包含欄位 "${fieldName}"，但實際不存在`,
  );
});
```

### Pattern 2: 驗證欄位不存在

```gherkin
And 查詢結果不應包含欄位 "password"
And 查詢結果不應包含欄位 "content.raw"
```

```typescript
Then('查詢結果不應包含欄位 {string}', function (this: CustomWorld, fieldName: string) {
  const result = this.lastResult as Record<string, unknown>;
  assert.ok(result, '查詢結果不存在，操作可能已失敗');

  // 支援巢狀欄位（如 "content.raw"）
  const keys = fieldName.split('.');
  let current: unknown = result;
  for (const key of keys) {
    if (current == null || typeof current !== 'object' || !(key in (current as object))) {
      return; // 欄位不存在，符合期望
    }
    current = (current as Record<string, unknown>)[key];
  }

  assert.fail(`查詢結果不應包含欄位 "${fieldName}"，但實際存在，值為：${JSON.stringify(current)}`);
});
```

### Pattern 3: 驗證欄位值

```gherkin
And 查詢結果的 "status" 應為 "publish"
And 查詢結果的 "name" 應為 "New Name"
```

```typescript
Then('查詢結果的 {string} 應為 {string}', function (this: CustomWorld, fieldName: string, expectedValue: string) {
  const result = this.lastResult as Record<string, unknown>;
  assert.ok(result, '查詢結果不存在，操作可能已失敗');
  assert.strictEqual(
    String(result[fieldName]),
    expectedValue,
    `查詢結果的 "${fieldName}" 預期為 "${expectedValue}"，實際為 "${result[fieldName]}"`,
  );
});
```

### Pattern 4: 驗證可見狀態集合包含

```gherkin
And 可見狀態集合應包含 "publish"
And 可見狀態集合應包含 "draft"
```

```typescript
Then('可見狀態集合應包含 {string}', function (this: CustomWorld, status: string) {
  const result = this.lastResult as { visibleStatuses: string[] };
  assert.ok(result, '查詢結果不存在，操作可能已失敗');
  assert.ok(
    Array.isArray(result.visibleStatuses),
    `查詢結果應包含 visibleStatuses 陣列，實際為：${JSON.stringify(result)}`,
  );
  assert.ok(
    result.visibleStatuses.includes(status),
    `可見狀態集合應包含 "${status}"，實際為：[${result.visibleStatuses.join(', ')}]`,
  );
});
```

### Pattern 5: 驗證可見狀態集合不包含

```gherkin
And 可見狀態集合不應包含 "private"
And 可見狀態集合不應包含 "trash"
```

```typescript
Then('可見狀態集合不應包含 {string}', function (this: CustomWorld, status: string) {
  const result = this.lastResult as { visibleStatuses: string[] };
  assert.ok(result, '查詢結果不存在，操作可能已失敗');
  assert.ok(
    Array.isArray(result.visibleStatuses),
    `查詢結果應包含 visibleStatuses 陣列，實際為：${JSON.stringify(result)}`,
  );
  assert.ok(
    !result.visibleStatuses.includes(status),
    `可見狀態集合不應包含 "${status}"，但實際包含。集合：[${result.visibleStatuses.join(', ')}]`,
  );
});
```

### Pattern 6: 驗證分頁計數

```gherkin
And 分頁結果的 total 應為 5
And 分頁結果的 totalPages 應為 3
```

```typescript
Then('分頁結果的 total 應為 {int}', function (this: CustomWorld, expectedTotal: number) {
  const result = this.lastResult as { total: number };
  assert.ok(result, '查詢結果不存在，操作可能已失敗');
  assert.strictEqual(
    result.total,
    expectedTotal,
    `分頁結果的 total 預期為 ${expectedTotal}，實際為 ${result.total}`,
  );
});

Then('分頁結果的 totalPages 應為 {int}', function (this: CustomWorld, expectedTotalPages: number) {
  const result = this.lastResult as { totalPages: number };
  assert.ok(result, '查詢結果不存在，操作可能已失敗');
  assert.strictEqual(
    result.totalPages,
    expectedTotalPages,
    `分頁結果的 totalPages 預期為 ${expectedTotalPages}，實際為 ${result.totalPages}`,
  );
});
```

### Pattern 7: 驗證分頁結果順序（DataTable）

```gherkin
And 分頁結果應包含以下文章 ID（依序）：
  | postId   |
  | POST-003 |
  | POST-002 |
  | POST-001 |
```

```typescript
import { Then } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import assert from 'node:assert/strict';

Then(
  '分頁結果應包含以下文章 ID（依序）：',
  function (this: CustomWorld, table: DataTable) {
    const result = this.lastResult as { items: { id: string }[] };
    assert.ok(result, '查詢結果不存在，操作可能已失敗');
    assert.ok(
      Array.isArray(result.items),
      `查詢結果應包含 items 陣列，實際為：${JSON.stringify(result)}`,
    );

    const expectedIds = table.hashes().map((row) => row['postId']);
    const actualIds = result.items.map((item) => item.id);

    assert.deepStrictEqual(
      actualIds,
      expectedIds,
      `分頁結果順序不符\n預期：[${expectedIds.join(', ')}]\n實際：[${actualIds.join(', ')}]`,
    );
  },
);
```

### Pattern 8: 驗證巢狀欄位存在（FilterResponseByContext）

```gherkin
And 查詢結果的 "content" 應包含 "rendered" 子欄位
And 查詢結果的 "content" 不應包含 "raw" 子欄位
```

```typescript
Then(
  '查詢結果的 {string} 應包含 {string} 子欄位',
  function (this: CustomWorld, parentField: string, childField: string) {
    const result = this.lastResult as Record<string, unknown>;
    assert.ok(result, '查詢結果不存在，操作可能已失敗');

    const parent = result[parentField] as Record<string, unknown> | undefined;
    assert.ok(
      parent != null && typeof parent === 'object',
      `查詢結果應包含欄位 "${parentField}"，但不存在或不是物件`,
    );
    assert.ok(
      childField in parent && parent[childField] !== undefined,
      `查詢結果的 "${parentField}" 應包含子欄位 "${childField}"，但不存在`,
    );
  },
);

Then(
  '查詢結果的 {string} 不應包含 {string} 子欄位',
  function (this: CustomWorld, parentField: string, childField: string) {
    const result = this.lastResult as Record<string, unknown>;
    assert.ok(result, '查詢結果不存在，操作可能已失敗');

    const parent = result[parentField] as Record<string, unknown> | undefined;
    if (parent == null || typeof parent !== 'object' || !(childField in parent)) {
      return; // 欄位不存在，符合期望
    }
    assert.fail(
      `查詢結果的 "${parentField}" 不應包含子欄位 "${childField}"，但實際存在，值為：${JSON.stringify(parent[childField])}`,
    );
  },
);
```

### Pattern 9: 驗證分頁導覽資訊

```gherkin
And 分頁結果應包含下一頁導覽資訊
And 分頁結果不應包含上一頁導覽資訊
```

```typescript
Then('分頁結果應包含下一頁導覽資訊', function (this: CustomWorld) {
  const result = this.lastResult as { nextPage: unknown };
  assert.ok(result, '查詢結果不存在，操作可能已失敗');
  assert.ok(
    result.nextPage != null,
    `分頁結果應包含下一頁導覽資訊，但 nextPage 為 null/undefined`,
  );
});

Then('分頁結果不應包含上一頁導覽資訊', function (this: CustomWorld) {
  const result = this.lastResult as { prevPage: unknown };
  assert.ok(result, '查詢結果不存在，操作可能已失敗');
  assert.ok(
    result.prevPage == null,
    `分頁結果不應包含上一頁導覽資訊，但 prevPage 為 ${JSON.stringify(result.prevPage)}`,
  );
});
```

---

## World 物件用法

| 物件 | 用途 | 範例 |
|---|---|---|
| `this.lastResult` | 取得 Query Service 的回傳值 | `const result = this.lastResult as { visibleStatuses: string[] }` |
| `table.hashes()` | 讀取 Gherkin DataTable | `const rows = table.hashes()` |

> **注意**：System-ReadModel-Handler **不使用** `this.prisma`，所有資料來自 `this.lastResult`。

---

## 常用驗證技巧

### 型別斷言
```typescript
const result = this.lastResult as Record<string, unknown>;
// 或更具體的型別：
const result = this.lastResult as { visibleStatuses: string[]; total: number };
```

### 巢狀欄位存取
```typescript
const keys = fieldName.split('.');
let current: unknown = result;
for (const key of keys) {
  current = (current as Record<string, unknown>)[key];
}
```

### Assert 訊息模板
```typescript
assert.ok(
  condition,
  `預期 ${expected}，實際 ${actual}`,
);
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── read-model-then/
    ├── query-result-field-exists.ts       # 欄位存在性（Pattern 1, 2）
    ├── query-result-field-value.ts        # 欄位值（Pattern 3）
    ├── visible-statuses.ts                # 可見狀態集合（Pattern 4, 5）
    ├── paginated-result-total.ts          # 分頁計數（Pattern 6）
    ├── paginated-result-order.ts          # 分頁排序（Pattern 7）
    ├── nested-field-exists.ts             # 巢狀欄位（Pattern 8）
    └── paginated-result-navigation.ts     # 分頁導覽（Pattern 9）
```

---

**文件版本**：System-Actor E2E cucumber-js Version 1.0
**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
