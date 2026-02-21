# Bridge-Query-Handler — Code Patterns (cucumber-nextjs)

> 對應核心文件：`handlers/Bridge-Query-Handler.core.md`

## Pattern 1: 查詢部署日誌

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('查詢已建立的網站 {string} 的部署日誌', async function (this: CustomWorld, websiteName: string) {
  /**[事件風暴部位: Bridge Query - GetWebsiteDeploymentLogs]*/

  // Bridge: Name → ID 查找
  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

  // 產生 JWT Token
  const userId = this.ids.get('current_user') ?? 'USER-DEFAULT';
  const token = this.jwtHelper.generateToken({ userId });

  // 呼叫既有 API
  const response = await this.apiClient.get(
    `/api/v1/websites/${websiteId}/logs?type=deployment`,
    { headers: { Authorization: `Bearer ${token}` } },
  );
  this.lastResponse = response;
});
```

## Pattern 2: 查詢網站詳細資料

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

When('查詢已建立的網站 {string} 的詳細資料', async function (this: CustomWorld, websiteName: string) {
  /**[事件風暴部位: Bridge Query - GetWebsiteDetail]*/

  const websiteId = this.ids.get(websiteName);
  if (!websiteId) {
    throw new Error(`找不到網站 '${websiteName}' 的 ID`);
  }

  const userId = this.ids.get('current_user') ?? 'USER-DEFAULT';
  const token = this.jwtHelper.generateToken({ userId });

  const response = await this.apiClient.get(
    `/api/v1/websites/${websiteId}`,
    { headers: { Authorization: `Bearer ${token}` } },
  );
  this.lastResponse = response;
});
```

---

## Critical Rules 程式碼範例

### R1: 必須從 this.ids 查找 ID

```typescript
// 正確
const websiteId = this.ids.get(websiteName);

// 錯誤
const websiteId = 'WEB-001';
```

### R2: 使用 this.apiClient 呼叫 API

```typescript
// 正確：透過 API
const response = await this.apiClient.get(`/api/v1/websites/${websiteId}`);
this.lastResponse = response;

// 錯誤：直接查 DB
const website = await this.repos.website.findById(websiteId);
```

### R3: 儲存到 this.lastResponse

```typescript
// 正確
this.lastResponse = response;

// 錯誤
this.lastResult = response;
```

### R4: 必須附帶 JWT Token

```typescript
// 正確：附帶 Token
const userId = this.ids.get('current_user') ?? 'USER-DEFAULT';
const token = this.jwtHelper.generateToken({ userId });
const response = await this.apiClient.get(url, {
  headers: { Authorization: `Bearer ${token}` },
});
```

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── orchestrator-query/              # Orchestrator Bridge Query Steps
    ├── index.ts
    ├── query-deployment-logs.ts     # 查詢部署日誌
    └── query-website-detail.ts      # 查詢網站詳情
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
