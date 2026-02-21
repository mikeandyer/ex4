# Query-Handler Patterns (TypeScript + Cucumber-js + Next.js)

> 本檔案包含 Query-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/Query-Handler.core.md`

---

## Import Pattern

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
```

---

## 關鍵概念

### 1. 從 this.ids 取得 ID

```typescript
const userId = this.ids.get(userName);
if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID`);
```

### 2. 產生 JWT Token

```typescript
const token = this.jwtHelper.generateToken(userId);
```

### 3. 構建 URL

**Path Parameters**：
```typescript
const url = `${this.baseUrl}/v1/websites/${websiteId}`;
```

**Query Parameters**：
```typescript
const params = new URLSearchParams({ status: 'ACTIVE' });
const url = `${this.baseUrl}/v1/websites?${params}`;
```

### 4. 執行 HTTP GET 請求

```typescript
const response = await fetch(url, {
  headers: { 'Authorization': `Bearer ${token}` },
});
```

### 5. 儲存 response 到 World

```typescript
this.lastResponse = response;
```

**重要**：不在 Query Handler 中驗證 response 內容，由 ReadModel-Then-Handler 處理。

---

## Pattern Examples

### Query 單一記錄

```gherkin
When 用戶 "Alice" 查詢網站 "WEB-001" 的詳情
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢網站 {string} 的詳情', async function (this: CustomWorld, userName: string, websiteId: string) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID`);

  const token = this.jwtHelper.generateToken(userId);

  const response = await fetch(`${this.baseUrl}/v1/websites/${websiteId}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
```

### Query 列表（無 Query Parameters）

```gherkin
When 用戶 "Alice" 查詢網站列表
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢網站列表', async function (this: CustomWorld, userName: string) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID`);

  const token = this.jwtHelper.generateToken(userId);

  const response = await fetch(`${this.baseUrl}/v1/websites`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
```

### Query 列表（有 Query Parameters）

```gherkin
When 用戶 "Alice" 查詢狀態為 "ACTIVE" 的網站列表
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢狀態為 {string} 的網站列表', async function (this: CustomWorld, userName: string, status: string) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID`);

  const token = this.jwtHelper.generateToken(userId);

  const params = new URLSearchParams({ status });
  const response = await fetch(`${this.baseUrl}/v1/websites?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
```

---

## Critical Rules（程式碼範例）

### R1: 儲存 response 到 this.lastResponse

```typescript
// ✅ 正確：儲存 response
this.lastResponse = response;

// ❌ 錯誤：沒有儲存
const response = await fetch(...);
// ReadModel-Then-Handler 無法驗證
```

### R2: 使用 HTTP GET method

```typescript
// ✅ 正確：使用 GET（預設）
const response = await fetch(url, { headers: { ... } });

// ❌ 錯誤：使用 POST
const response = await fetch(url, { method: 'POST', ... });
```

### R5: 不在 Query Handler 中驗證 response 內容

```typescript
// ✅ 正確：不驗證內容
this.lastResponse = response;

// ❌ 錯誤：在 Query Handler 中驗證
const data = await response.json();
assert.strictEqual(data.status, 'ACTIVE'); // 應該在 ReadModel-Then-Handler 中
```

### R6: Query Parameters 使用 URLSearchParams

```typescript
// ✅ 正確：使用 URLSearchParams
const params = new URLSearchParams({ status: 'ACTIVE' });
const url = `${this.baseUrl}/v1/websites?${params}`;

// ❌ 錯誤：手動拼接
const url = `${this.baseUrl}/v1/websites?status=ACTIVE`;
```

### R7: Path Parameters 使用 template literal

```typescript
// ✅ 正確：使用 template literal
const url = `${this.baseUrl}/v1/websites/${websiteId}`;

// ❌ 錯誤：字串拼接
const url = this.baseUrl + '/v1/websites/' + websiteId;
```

---

## 不需要認證的 API

```gherkin
When 用戶查詢公開的方案定價
```

```typescript
When('用戶查詢公開的方案定價', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/v1/pricing`);
  this.lastResponse = response;
});
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── query/
    ├── get-website-list.ts
    ├── get-website-detail.ts
    └── get-pricing.ts
```

---

**適用框架**：TypeScript + Cucumber-js + Next.js (App Router)
