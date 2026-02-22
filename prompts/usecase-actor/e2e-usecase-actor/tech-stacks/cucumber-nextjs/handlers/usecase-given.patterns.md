# UseCase Given — Code Patterns (cucumber-nextjs)

> 對應核心 Handler：`handlers/UseCase-Given-Handler.core.md`

## Pattern A：參數設定

```typescript
// ${STEP_DEFINITIONS_DIR}/usecase-actor/usecase-given/params.ts

import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Fields whose values are symbolic user/entity names that must be resolved to DB UUIDs.
// These map to the DB id column via this.ids (populated by aggregate-given steps).
const ID_RESOLUTION_FIELDS = new Set(['user_id', 'requester_id']);

function toSnakeToCamel(key: string): string {
  return key.replace(/_([a-z])/g, (_, c: string) => c.toUpperCase());
}

Given(/^UseCase 參數：(.+)$/, async function (this: CustomWorld, paramsString: string) {
  // Parse key "value" pairs separated by full-width commas「，」
  const raw: Record<string, string> = {};
  const matches = paramsString.matchAll(/(\w+)\s+"([^"]+)"/g);
  for (const match of matches) {
    raw[match[1]] = match[2];
  }

  // 1. Convert snake_case keys → camelCase (to match Domain Service command interfaces).
  // 2. Resolve user/requester ID fields from symbolic names (e.g. "admin01") to actual
  //    DB UUIDs via this.ids, which is populated by aggregate-given steps.
  //    Without this, command.requesterId is undefined → Service throws "authentication required".
  const params: Record<string, string> = {};
  for (const [key, value] of Object.entries(raw)) {
    const camelKey = toSnakeToCamel(key);
    if (ID_RESOLUTION_FIELDS.has(key)) {
      params[camelKey] = this.ids.get(value) ?? value;
    } else {
      params[camelKey] = value;
    }
  }

  this.useCaseParams = params;
});
```

## Pattern B：Service 錯誤模擬

```typescript
// ${STEP_DEFINITIONS_DIR}/usecase-actor/usecase-given/service-stubs.ts

import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('{word} 回傳錯誤', async function (this: CustomWorld, serviceClass: string) {
  this.serviceStubs[serviceClass] = {
    execute: async () => { throw new Error(`${serviceClass} failed`); },
  };
});
```
