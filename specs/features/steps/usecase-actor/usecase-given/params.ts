// UseCase-Given Pattern A: 參數設定
// Handler: prompts/usecase-actor/e2e-usecase-actor/handlers/UseCase-Given-Handler.core.md
//
// 匹配步驟：
//   Given UseCase 參數：user_id "USER-01"，requester_id "USER-01"，requester_role "AUTHOR"
//   Given UseCase 參數：user_id "USER-01"，requester_id "USER-01"，requester_role "AUTHOR"，context "edit"
//   Given UseCase 參數：user_id "USER-01"，uuid "UUID-001"，requester_id "USER-01"，requester_role "AUTHOR"，name "New Name"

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

  // Convert snake_case keys to camelCase (to match Domain Service command interfaces).
  // Resolve user/requester ID fields from symbolic names (e.g. "admin01") to actual
  // DB UUIDs via this.ids, which is populated by aggregate-given steps.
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
