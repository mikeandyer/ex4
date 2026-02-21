# Conventions (cucumber-nextjs)

## File Naming
- 所有 TypeScript 檔案使用 **kebab-case** 命名，副檔名 `.ts`
- 範例：`create-website.ts`, `fake-nginx.ts`, `domain-service.ts`
- Prisma Schema 檔案：`prisma/schema.prisma`

## Module System
- 使用 ES Module（`import` / `export`）
- 每個目錄的 `index.ts` 作為 barrel file，匯出公開介面

## Step Definition Syntax

```typescript
import { Given, When, Then } from '@cucumber/cucumber';
import { CustomWorld } from '../support/world';

When('系統為網站 {string} 設定 DNS', async function (this: CustomWorld, websiteId: string) {
  // ...
});
```

- 使用 `import { Given, When, Then } from '@cucumber/cucumber'` 匯入
- 裝飾器語法：`Given(...)`, `When(...)`, `Then(...)`
- 函式使用 `function` 關鍵字（非箭頭函式），以綁定 `this` 為 World 物件

## World Object
cucumber-js 的 `World` 物件掛載測試所需的共用資源：

| 屬性 | 說明 |
|------|------|
| `this.prisma` | Prisma Client 實例 |
| `this.services` | Service 實例物件 |
| `this.external` | 外部服務 Fake 實例物件 |
| `this.repos` | Repository 實例物件 |
| `this.ids` | 測試中產生的 ID 對應 Map |
| `this.lastError` | 上一個 Command 執行時捕獲的例外（成功時為 null） |
| `this.lastResult` | 上一個 Service 的回傳值 |

## Parameter Types
- 字串：`{string}` → 自動解析，Gherkin 中使用引號 `"value"`
- 整數：`{int}` → 自動轉型為 `number`
- 浮點數：`{float}` → 自動轉型為 `number`

## DataTable & DocString
- DataTable：透過函式參數 `table: DataTable` 取得，使用 `table.hashes()` 轉為物件陣列
- DocString：透過函式參數 `docString: string` 取得

## Test Runner

```bash
# 執行所有測試（排除 @ignore 標記）
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

## ORM
- 使用 **Prisma** 做為 ORM
- 新增/更新使用 `prisma.model.upsert()` 或 `prisma.model.create()`
- 查詢使用 `prisma.model.findUnique()` 或 `prisma.model.findFirst()`

## Dependency Management
- 依賴清單記錄在 `package.json`
- 安裝指令：`npm install`

## Port Interface
- 使用 TypeScript `interface` 定義 Port 介面
- 所有方法標記為 async（回傳 `Promise`）

```typescript
// app/ports/nginx-port.ts

export interface NginxPort {
  addRoute(domain: string, target: string): Promise<void>;
  removeRoute(domain: string): Promise<void>;
}
```

## Fake Implementation
- Fake 類別實作對應的 Port Interface
- 使用 in-memory 資料結構模擬狀態

```typescript
// specs/features/helpers/fake-nginx.ts

import { NginxPort } from '@/app/ports/nginx-port';

export class FakeNginx implements NginxPort {
  private routes = new Map<string, string>();

  async addRoute(domain: string, target: string): Promise<void> {
    this.routes.set(domain, target);
  }

  async removeRoute(domain: string): Promise<void> {
    this.routes.delete(domain);
  }
}
```

## Service
- Service 類別透過 constructor 注入依賴（Constructor Injection）
- 業務邏輯統一放在 `execute()` 方法

```typescript
// app/services/domain-service/create-website-service.ts

export class CreateWebsiteService {
  constructor(
    private readonly websiteRepo: WebsiteRepository,
    private readonly nginxPort: NginxPort,
  ) {}

  async execute(command: CreateWebsiteCommand): Promise<void> {
    // ...
  }
}
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
