# Command-Handler Patterns (TypeScript + Cucumber-js + Next.js)

> 本檔案包含 Command-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/Command-Handler.core.md`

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
if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID，請先建立用戶`);
```

### 2. 產生 JWT Token

```typescript
const token = this.jwtHelper.generateToken(userId);
```

### 3. 構建 Request Body（camelCase）

```typescript
const requestBody = { siteName: 'My Blog', industryTheme: 'TECHNOLOGY' };
```

### 4. 執行 HTTP 請求

```typescript
const response = await fetch(`${this.baseUrl}/v1/websites`, {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${token}`,
  },
  body: JSON.stringify(requestBody),
});
```

### 5. 儲存 response 到 World

```typescript
this.lastResponse = response;
```

**重要**：不驗證 Response（不使用 `assert`），由 Then 步驟處理。

---

## Pattern Examples

### When + Command（POST 建立資源）

```gherkin
When 用戶 "Alice" 建立網站，名稱為 "My Blog"
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立網站，名稱為 {string}', async function (this: CustomWorld, userName: string, siteName: string) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID`);

  const token = this.jwtHelper.generateToken(userId);

  const response = await fetch(`${this.baseUrl}/v1/websites`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ name: siteName }),
  });

  this.lastResponse = response;
});
```

### When + Command（DELETE 刪除資源）

```gherkin
When 用戶 "Alice" 刪除網站 "WEB-001"
```

```typescript
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 刪除網站 {string}', async function (this: CustomWorld, userName: string, websiteId: string) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID`);

  const token = this.jwtHelper.generateToken(userId);

  const response = await fetch(`${this.baseUrl}/v1/websites/${websiteId}`, {
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
```

### Given + Command（已完成的動作）

```gherkin
Given 用戶 "Alice" 已建立網站 "My Blog"
```

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 已建立網站 {string}', async function (this: CustomWorld, userName: string, siteName: string) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID`);

  const token = this.jwtHelper.generateToken(userId);

  const response = await fetch(`${this.baseUrl}/v1/websites`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ name: siteName }),
  });

  this.lastResponse = response;

  // 從 response 提取 ID
  if (response.ok) {
    const data = await response.json();
    if (data.id) {
      this.ids.set(siteName, data.id);
    }
  }
});
```

---

## Critical Rules（程式碼範例）

### R1: Command 不驗證 Response

```typescript
// ✅ 正確：不驗證，只儲存
this.lastResponse = response;

// ❌ 錯誤：在 Command 中驗證
assert.strictEqual(response.status, 200); // 應該在 Then 中驗證
```

### R3: 必須從 this.ids 取得 user_id

```typescript
// ✅ 正確：從 this.ids 取得
const userId = this.ids.get(userName);
if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID`);

// ❌ 錯誤：直接使用用戶名稱
const token = this.jwtHelper.generateToken(userName);
```

### R5: 必須儲存 response 到 this.lastResponse

```typescript
// ✅ 正確：儲存 response
this.lastResponse = response;

// ❌ 錯誤：沒有儲存
const response = await fetch(...);
// Then 無法驗證
```

### R8: HTTP Method 選擇

```typescript
// POST：創建資源
await fetch(`${this.baseUrl}/v1/websites`, { method: 'POST', ... });

// PUT：完整更新資源
await fetch(`${this.baseUrl}/v1/websites/${id}`, { method: 'PUT', ... });

// PATCH：部分更新資源
await fetch(`${this.baseUrl}/v1/websites/${id}`, { method: 'PATCH', ... });

// DELETE：刪除資源
await fetch(`${this.baseUrl}/v1/websites/${id}`, { method: 'DELETE', ... });
```

### R9: API Endpoint Path 必須嚴格遵循 api.yml

```typescript
// ✅ 正確：path 來自 api.yml
await fetch(`${this.baseUrl}/v1/websites`, { ... });

// ❌ 錯誤：自行發明的 path
await fetch(`${this.baseUrl}/api/website/create`, { ... });
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── commands/
    ├── create-website.ts
    ├── delete-website.ts
    └── update-website.ts
```

---

**適用框架**：TypeScript + Cucumber-js + Next.js (App Router)
