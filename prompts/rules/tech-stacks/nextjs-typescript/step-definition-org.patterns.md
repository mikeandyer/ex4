# Step Definition 組織規範 — Next.js Cucumber.js Code Patterns

> 對應核心規範：`../../Step-Definition組織規範.core.md`

---

## 目錄結構範例

```
specs/features/
├── support/
│   ├── world.ts               # Cucumber World（共享狀態）
│   └── globalSetup.ts         # 全域 setup/teardown
├── steps/
│   ├── aggregate_given/       # Given: 建立 Aggregate 狀態
│   │   ├── lesson-progress.ts
│   │   ├── user.ts
│   │   └── journey.ts
│   ├── commands/              # When: 執行 Command
│   │   ├── update-video-progress.ts
│   │   └── subscribe-journey.ts
│   ├── query/                 # When: 執行 Query
│   │   └── get-lesson-progress.ts
│   ├── aggregate_then/        # Then: 驗證 Aggregate 狀態
│   │   └── lesson-progress.ts
│   ├── readmodel_then/        # Then: 驗證 ReadModel 結果
│   │   └── progress-result.ts
│   ├── common_then/           # Then: 通用驗證（成功/失敗）
│   │   ├── success.ts
│   │   └── failure.ts
│   └── helpers/               # 共用輔助函式
│       ├── status-mapping.ts
│       └── context-helpers.ts
└── *.feature                  # Feature Files
```

---

## Step Definition 匯入

Cucumber.js 使用自動發現模式，不需要顯式匯入。在 `cucumber.js` 設定檔中指定 step definition 路徑：

```javascript
// cucumber.js
module.exports = {
  default: {
    require: ['specs/features/steps/**/*.ts'],
    requireModule: ['ts-node/register'],
  },
};
```

---

## Step Definition 語法

```typescript
// specs/features/steps/aggregate_given/user.ts
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../support/world';

Given('用戶 "{string}" 已登入', async function (this: CustomWorld, userName: string) {
  // 從 this（Cucumber World）取得依賴
  const prisma = this.prisma;
  // ...
  this.ids.set(userName, userId);
});
```

---

## 共用邏輯提取

### 狀態映射

```typescript
// specs/features/steps/helpers/status-mapping.ts

export const STATUS_MAPPING: Record<string, string> = {
  '進行中': 'IN_PROGRESS',
  '已完成': 'COMPLETED',
  '未開始': 'NOT_STARTED',
};

export function mapStatus(chineseStatus: string): string {
  return STATUS_MAPPING[chineseStatus] ?? chineseStatus;
}
```

### Context 操作

```typescript
// specs/features/steps/helpers/context-helpers.ts
import { CustomWorld } from '../support/world';

export function getUserId(world: CustomWorld, userName: string): string {
  const userId = world.ids.get(userName);
  if (!userId) {
    throw new Error(`找不到用戶 '${userName}' 的 ID`);
  }
  return userId;
}

export function storeUserId(world: CustomWorld, userName: string, userId: string): void {
  world.ids.set(userName, userId);
}
```
