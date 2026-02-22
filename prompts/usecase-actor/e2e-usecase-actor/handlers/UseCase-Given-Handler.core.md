# UseCase Given Handler

## 觸發條件

當 UseCase Feature File 中出現 `Given` 語句。

---

## Pattern A：參數設定

**觸發**：`Given UseCase 參數：<參數列表>`

```typescript
Given(/^UseCase 參數：(.+)$/, async function (this: UseCaseWorld, paramsString: string) {
  this.useCaseParams = parseParams(paramsString, this.ids);
});
```

**關鍵規則（必須實作）**：

1. **snake_case → camelCase**：Feature File 的參數名稱使用 snake_case（`user_id`、`requester_id`、`app_id`），但 Domain Service 的 Command 介面使用 camelCase（`userId`、`requesterId`、`appId`）。解析後必須將所有 key 轉換為 camelCase，否則 `command.requesterId` 為 `undefined`，造成 Service 拋出 `authentication required`。

2. **ID 欄位解析**：`user_id`、`requester_id` 的值在 Feature File 中是符號名稱（如 `"admin01"`），而 Domain Service 做 `prisma.user.findUnique({ where: { id: requesterId } })` 需要真實的 DB UUID。必須透過 `this.ids.get(value)` 取得實際 UUID（由 `系統中有以下用戶：` 等 aggregate-given 步驟寫入）。

   ```
   Feature: user_id "admin01"   → camelCase key: userId
                                 → resolved value: this.ids.get("admin01") → actual UUID
   ```

3. **非 ID 欄位保持原值**：`name`、`context`、`app_id`（值為真實 UUID 格式）等欄位只需 key 轉 camelCase，值不做解析。

## Pattern B：Service 錯誤模擬

**觸發**：`Given <ServiceClassName> 回傳錯誤`

```typescript
Given('{word} 回傳錯誤', async function (this: UseCaseWorld, serviceClass: string) {
  this.serviceStubs[serviceClass] = {
    execute: async () => { throw new Error(`${serviceClass} failed`); }
  };
});
```

**關鍵規則**：
- Pattern A 儲存至 `this.useCaseParams`（camelCase key，ID 欄位已解析為真實 UUID）
- Pattern B 儲存至 `this.serviceStubs`，When 步驟建構 UseCase 時注入
