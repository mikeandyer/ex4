# 05 Real Adapter — Code Patterns (cucumber-nextjs)

> 對應核心文件：`05-Orchestrator-Real-Adapter.core.md`

## 切換 DI 注入模式

```typescript
// Stub 模式（綠燈階段）
const useCase = new CreatePostUseCase({
  checkPermissionsService: spyCheckPermissions,
  insertPostService: spyInsertPost,
});

// Real 模式（本階段）
const useCase = new CreatePostUseCase({
  checkPermissionsService: new CheckPermissionsService(realRepository),
  insertPostService: new InsertPostService(realRepository),
});
```

## 測試指令

```bash
# Stub 模式回歸
npx cucumber-js specs/features/api-endpoint/{resource}/orchestrator/ --tags "not @ignore"

# Real 模式驗證
ADAPTER_MODE=real npx cucumber-js specs/features/api-endpoint/{resource}/orchestrator/ --tags "not @ignore"
```

## 常見整合問題

| 問題 | 原因 | 修正 |
|------|------|------|
| 參數型別不匹配 | Stub 接受 any，真實 Service 要求特定型別 | 修正 UseCase 的參數轉換 |
| 回傳結構不同 | Stub 回傳簡化物件 | 修正 Then 步驟的斷言 |
| 錯誤類型不同 | Stub 拋 Error，真實拋 DomainError | 修正錯誤驗證邏輯 |
