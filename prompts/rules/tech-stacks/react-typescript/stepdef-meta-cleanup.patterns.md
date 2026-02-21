# Meta 註記清理規範 — Playwright-BDD TypeScript Code Patterns

> 對應核心規範：`../../StepDef-Meta註記清理規範.core.md`

---

## 範例

**重構前：**
```typescript
Given('用戶 "{string}" 已登入', async ({ page, world }, userName: string) => {
  // TODO: [事件風暴部位: Page Setup - Auth State]
  // TODO: 參考 Page-Setup-Handler.md 實作
  await world.strategy.ensureUserExists(userName);
  const token = world.strategy.getAuthToken(userName);

  await page.addInitScript((t) => {
    localStorage.setItem('auth_token', t);
  }, token);

  world.currentUser = userName;
  world.authToken = token;
});
```

**重構後：**
```typescript
Given('用戶 "{string}" 已登入', async ({ page, world }, userName: string) => {
  await world.strategy.ensureUserExists(userName);
  const token = world.strategy.getAuthToken(userName);

  await page.addInitScript((t) => {
    localStorage.setItem('auth_token', t);
  }, token);

  world.currentUser = userName;
  world.authToken = token;
});
```
