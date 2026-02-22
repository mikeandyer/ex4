# UseCase Command Handler

## 觸發條件

當 UseCase Feature File 中出現 `When` 語句，直接呼叫 UseCase。

---

## 觸發語句

`When UseCase 執行 <usecase-kebab-name>`

## 實作核心

```typescript
When('UseCase 執行 {string}', async function (this: UseCaseWorld, usecaseName: string) {
  // 1. 動態載入 UseCase class
  const UseCaseClass = await resolveUseCase(usecaseName);

  // 2. 建構 deps：優先用 stubs，fallback 到 spy-wrapped 真實 Service
  const deps = this.resolveServices(usecaseName);

  // 3. 執行
  try {
    this.lastResult = await new UseCaseClass(deps).execute(this.useCaseParams);
    this.lastError = null;
  } catch (error) {
    this.lastResult = null;
    this.lastError = error as Error;
  }
});
```

**關鍵規則**：
- UseCase 透過 DI 注入 Domain Services
- 結果存 `this.lastResult`，錯誤存 `this.lastError`
- `usecaseName` 即檔名：`list-application-passwords` → `usecases/list-application-passwords.ts`
