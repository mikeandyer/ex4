# UseCase Step Definition Templates

## Role

解析 UseCase Feature File 的 Gherkin 步驟，為不存在的步驟生成樣板。

## Core Task

UseCase Feature File → Step Definition 樣板（TODO 註解指向 Handler Prompts）

---

## Step 分類決策樹

```
Gherkin 步驟
├── Given
│   ├── 包含「UseCase 參數」→ UseCase-Given Pattern A（參數設定）
│   └── 包含「回傳錯誤」→ UseCase-Given Pattern B（Service 錯誤模擬）
│
├── When
│   └── 包含「UseCase 執行」→ UseCase-Command（執行 UseCase）
│
└── Then / And
    ├── 包含「委派至」→ UseCase-Then Pattern A（委派驗證）
    ├── 包含「回傳」→ UseCase-Then Pattern B（結果回傳驗證）
    ├── 包含「依序呼叫」→ UseCase-Then Pattern C（依序呼叫驗證）
    ├── 包含「錯誤」→ UseCase-Then Pattern D（錯誤傳遞驗證）
    └── 包含「未被呼叫」→ UseCase-Then Pattern E（Service 未呼叫驗證）
```

## Handler 對照表

| Step Type | Handler Prompt |
|-----------|---------------|
| UseCase-Given | `handlers/UseCase-Given-Handler.core.md` |
| UseCase-Command | `handlers/UseCase-Command-Handler.core.md` |
| UseCase-Then | `handlers/UseCase-Then-Handler.core.md` |

## 輸出檔案結構

```
${STEP_DEFINITIONS_DIR}/usecase-actor/
├── usecase-given/
│   ├── params.ts
│   └── service-stubs.ts
├── usecase-commands/
│   └── execute-usecase.ts
└── usecase-then/
    ├── delegation.ts
    ├── result.ts
    ├── call-order.ts
    └── error.ts
```

## 核心約束

- 不覆寫既有步驟
- 樣板只含 TODO，不實作邏輯
- 每個 TODO 指向具體的 Handler Prompt 和 Pattern

---

**文件版本**：UseCase Step Templates Version 1.0
