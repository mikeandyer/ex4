# System-Query-Handler Patterns (TypeScript cucumber-js)

> 本檔案包含 System-Query-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/System-Query-Handler.core.md`

---

## Import Pattern

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
```

## Service Retrieval Pattern

```typescript
// 從 this.services 取得 Domain Query Service
const service = this.services.resolvePostAccess;
```

## Try/Catch Execution Pattern

```typescript
try {
  const result = await service.execute({ postId, requesterId, requesterRole });
  this.lastResult = result;
  this.lastError = null;
} catch (error) {
  if (error instanceof Error && error.message === 'Not yet implemented') {
    throw new Error('Not yet implemented'); // 重新拋出 → cucumber-js 顯示 Failed
  }
  this.lastError = error instanceof Error ? error : new Error(String(error));
  this.lastResult = null;
}
```

---

## R1: 不使用 HTTP

```typescript
// ✅ 正確：直接呼叫 Query Service
const result = await this.services.resolvePostAccess.execute({ postId, requesterId });

// ❌ 錯誤：使用 HTTP
const response = await fetch('/wp/v2/posts/1', { ... });
```

## R5: result 完整儲存

```typescript
// ✅ 正確：完整儲存回傳值
this.lastResult = result; // result 是 VisibleStatusSet / FilteredPost / PaginatedResult 等

// ❌ 錯誤：只儲存部分值
this.lastResult = result.statuses; // 截斷 → ReadModel-Then 無法取得完整資訊
```

---

## Pattern Examples (TypeScript cucumber-js)

### Pattern 1: 存取控制查詢（ResolvePostAccess）

```gherkin
When 系統查詢文章 "POST-001" 的存取權限，requesterId "alice"，requesterRole "AUTHOR"
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When(
  '系統查詢文章 {string} 的存取權限，requesterId {string}，requesterRole {string}',
  async function (this: CustomWorld, postId: string, requesterId: string, requesterRole: string) {
    const service = this.services.resolvePostAccess;

    try {
      const result = await service.execute({ postId, requesterId, requesterRole });
      this.lastResult = result;
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw new Error('Not yet implemented');
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
```

### Pattern 2: 未認證用戶的存取控制查詢

```gherkin
When 系統以未認證身份查詢文章 "POST-001" 的存取權限
```

```typescript
When(
  '系統以未認證身份查詢文章 {string} 的存取權限',
  async function (this: CustomWorld, postId: string) {
    const service = this.services.resolvePostAccess;

    try {
      const result = await service.execute({ postId, requesterId: null, requesterRole: null });
      this.lastResult = result;
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw new Error('Not yet implemented');
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
```

### Pattern 3: 欄位過濾（FilterResponseByContext）

```gherkin
When 系統以 "view" context 過濾文章 "POST-001" 的回應欄位
```

```typescript
When(
  '系統以 {string} context 過濾文章 {string} 的回應欄位',
  async function (this: CustomWorld, context: string, postId: string) {
    const service = this.services.filterResponseByContext;

    try {
      const result = await service.execute({ postId, context });
      this.lastResult = result;
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw new Error('Not yet implemented');
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
```

### Pattern 4: 可見狀態解析（ResolveListVisibility）

```gherkin
When 系統解析文章列表可見狀態，requesterRole "AUTHOR"，requestedStatus "draft"
```

```typescript
When(
  '系統解析文章列表可見狀態，requesterRole {string}，requestedStatus {string}',
  async function (this: CustomWorld, requesterRole: string, requestedStatus: string) {
    const service = this.services.resolveListVisibility;

    try {
      const result = await service.execute({ requesterRole, requestedStatus });
      this.lastResult = result;
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw new Error('Not yet implemented');
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
```

### Pattern 5: 未認證用戶的可見狀態解析

```gherkin
When 系統以未認證身份解析文章列表可見狀態
```

```typescript
When(
  '系統以未認證身份解析文章列表可見狀態',
  async function (this: CustomWorld) {
    const service = this.services.resolveListVisibility;

    try {
      const result = await service.execute({ requesterId: null, requesterRole: null, requestedStatus: null });
      this.lastResult = result;
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw new Error('Not yet implemented');
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
```

### Pattern 6: 分頁查詢（BuildPaginatedResponse）

```gherkin
When 系統對文章集合執行分頁，page 1，per_page 10，orderby "date"，order "desc"
```

```typescript
When(
  '系統對文章集合執行分頁，page {int}，per_page {int}，orderby {string}，order {string}',
  async function (this: CustomWorld, page: number, perPage: number, orderby: string, order: string) {
    const service = this.services.buildPaginatedResponse;

    try {
      const result = await service.execute({ page, perPage, orderby, order });
      this.lastResult = result;
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw new Error('Not yet implemented');
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
```

---

## Query Service Structure Pattern

```typescript
// ${SRC_DIR}/services/resolve-post-access-service.ts

export interface ResolvePostAccessQuery {
  postId: string;
  requesterId: string | null;
  requesterRole: string | null;
}

export interface ResolvePostAccessResult {
  accessible: boolean;
}

export class ResolvePostAccessService {
  constructor(
    private readonly postRepo: PostRepository,
  ) {}

  async execute(query: ResolvePostAccessQuery): Promise<ResolvePostAccessResult> {
    throw new Error('Not yet implemented'); // 紅燈：尚未實作
  }
}
```

---

## hooks.ts Initialization Pattern

```typescript
Before(async function (this: CustomWorld) {
  // ... 現有初始化 ...

  // 初始化 Query Services（與 Command Services 並列）
  this.services = {
    // ... 現有 Command Services ...
    // Query Services:
    resolvePostAccess: new ResolvePostAccessService(this.repos.post),
    resolvePasswordProtection: new ResolvePasswordProtectionService(this.repos.post),
    filterResponseByContext: new FilterResponseByContextService(this.repos.post),
    resolveListVisibility: new ResolveListVisibilityService(),
    applyQueryFilters: new ApplyQueryFiltersService(this.repos.post),
    buildPaginatedResponse: new BuildPaginatedResponseService(this.repos.post),
  };
});
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── system-queries/          # System-Actor Query Step Definitions
    ├── resolve-post-access.ts
    ├── resolve-password-protection.ts
    ├── filter-response-by-context.ts
    ├── resolve-list-visibility.ts
    ├── apply-query-filters.ts
    └── build-paginated-response.ts
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
