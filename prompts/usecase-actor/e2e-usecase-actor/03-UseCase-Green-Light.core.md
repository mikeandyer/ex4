# UseCase 綠燈階段

## 目標

實作 UseCase 的 execute() 方法，讓所有測試通過。

---

## 前置檢查：紅燈確認（不可跳過）

```bash
npx cucumber-js specs/features/api-endpoint/{resource}/orchestrator/ --tags "not @ignore"

GO：所有 Scenario 失敗，原因為 "Not implemented"
NO-GO：有 Scenario 通過或因其他原因失敗
```

---

## 實作 UseCase

### 單一 Service（簡單委派）

```typescript
async execute(params) {
  return this.deps.listApplicationPasswordsService.execute(params);
}
```

### 多 Service（依序呼叫）

```typescript
async execute(params) {
  await this.deps.checkPermissionsService.execute(params);
  await this.deps.validateInputService.execute(params);
  const { slug } = await this.deps.generateSlugService.execute({ title: params.title });
  return this.deps.insertPostService.execute({ ...params, slug });
}
```

### 多 Service（含條件分支）

```typescript
async execute(params) {
  if (params.roleChange) {
    await this.deps.validateRoleChangeService.execute(params);
  } else {
    await this.deps.validateProfileUpdateService.execute(params);
  }
  return this.deps.persistUserService.execute(params);
}
```

### 回應豐富化（Service 回傳 void 或部分結構）

當 Domain Service 回傳 `void`（刪除操作常見），但 Feature 契約要求結構化結果（如 `{ deleted: true }`），UseCase 層負責補全。這是 UseCase 的正當責任，不算違反最小實作原則。

**場景 A：Service 回傳 void → UseCase 構造確認結果**

```typescript
// Service.execute() 回傳 void
async execute(params): Promise<{ deleted: boolean }> {
  await this.deps.deleteApplicationPasswordService.execute(params);
  return { deleted: true };
}
```

**場景 B：Service 回傳部分結構 → UseCase 補全欄位**

```typescript
// Service.execute() 回傳 { count: number }，Feature 要求 { deleted: true, count: number }
async execute(params): Promise<{ deleted: boolean; count: number }> {
  const result = await this.deps.deleteAllApplicationPasswordsService.execute(params);
  return { deleted: true, count: result.count };
}
```

**判斷規則**：讀取 Feature File 中 `Then 回傳 Domain Service 的結果：{ ... }` 的結構，與 Domain Service 介面的回傳型別對比：
- 若 Service 回傳 `void`：UseCase 必須 `await` 後自行構造回傳值
- 若 Service 回傳部分欄位：UseCase 從 service result 取值並補全缺少的欄位
- 若 Service 回傳完整結構：直接 `return this.deps.service.execute(params)`

---

## 常見錯誤與修正

| 錯誤 | 修正 |
|------|------|
| `Not implemented` | 實作 execute() |
| Service spy not called | 加入 Service 呼叫 |
| Wrong call order | 調整呼叫順序 |
| Error not propagated | 移除 try-catch |
| Unexpected service called | 修正 if-else 條件 |
| `Expected a result` / `result.deleted is undefined` | Service 回傳 void，UseCase 需用回應豐富化模式補全結構 |

---

## 修改範圍

**只修改**：`${SRC_DIR}/usecases/<name>.ts`
**不修改**：Domain Services、route.ts

## 核心約束

- 只修改 UseCase
- 最小實作
- 直接執行測試，不詢問用戶
- 錯誤預設向上傳遞

---

**文件版本**：UseCase Green-Light Version 1.0
