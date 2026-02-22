# Event-Then-Handler (System-Actor E2E Core)

## Trigger
Then 語句驗證**領域事件是否被觸發**

**識別規則**：
- 語句描述事件的觸發
- 常見句型（非窮舉）：「應觸發...事件」「事件應包含」
- 通常伴隨 DataTable 描述事件的欄位與值

**通用判斷**：如果 Then 是驗證系統操作後是否發送了預期的 Domain Event，就使用此 Handler

## Task
從共享上下文的事件列表查詢事件 → 驗證事件類型、欄位、值

## E2E 特色
- 從共享上下文取得已收集的事件
- Domain Service 內部透過 EventCollector 發送事件
- 事件在 When 步驟執行時自動收集
- 支援精確值匹配和存在性檢查（`(已設定)`）

---

## Steps

1. 從共享上下文取得事件列表
2. 依事件類型篩選
3. 驗證事件數量（通常為 1）
4. 逐欄位驗證：
   - 精確值：assert 欄位值 == 預期值
   - `(已設定)`：assert 欄位值 is not None

---

## EventCollector 概念

Domain Service 透過 EventCollector 發送領域事件。在測試環境中，EventCollector 將事件收集到共享上下文的事件列表。

### EventCollector Interface

EventCollector 提供三個核心方法：
- **emit**: 發送一個領域事件
- **get_events**: 取得所有已收集的事件
- **clear**: 清空所有事件

### DomainEvent 概念

DomainEvent 包含：
- **type**: 事件類型名稱（字串）
- **動態欄位**: 透過動態屬性存取機制，支援以 camelCase 欄位名直接存取事件資料

---

## Pattern Descriptions

### Pattern 1: 驗證事件觸發（DataTable）

驗證指定類型的事件被觸發，並逐欄位檢查事件內容。

```gherkin
And 應觸發 DeploymentCompleted 事件：
  | field                 | value       |
  | websiteId             | WEB-001     |
  | wordpressUrl          | (已設定)    |
  | wpAdminUrl            | (已設定)    |
  | wpAdminUser           | (已設定)    |
  | wpAdminPassword       | (已設定)    |
  | deploymentCompletedAt | (已設定)    |
```

- 篩選指定類型的事件
- 驗證至少存在一個該類型事件
- 逐欄位驗證：精確值匹配或 `(已設定)` 存在性檢查

### Pattern 2: 驗證事件未觸發

驗證沒有任何事件被觸發。

```gherkin
And 不應觸發任何事件
```

---

## `(已設定)` 標記

Feature File 中的 `(已設定)` 代表「NOT NULL」檢查：
- 不驗證具體值
- 只驗證欄位已被設定（值不為 None）
- 適用於系統自動產生的值（如 URL、時間戳記、密碼等）

---

## Critical Rules

### R1: 事件透過 EventCollector 收集
不從資料庫查詢事件，從共享上下文的事件列表取得。

### R2: 依事件類型篩選
用事件類型名稱（字串）篩選。

### R3: `(已設定)` 表示 NOT NULL
Feature File 中的 `(已設定)` 代表欄位值不為 None。

### R4: 精確值使用字串比較
將 actual_value 轉為字串與 expected_value 比較。

### R5: Assert 訊息包含事件資訊
提供清晰的失敗訊息，包含事件類型和已收集的事件列表。

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── event_then/
    └── deployment_completed.*    # 驗證 DeploymentCompleted 事件

${HELPERS_DIR}/
└── in_memory_event_collector.*   # InMemoryEventCollector

# Port 目錄（見 ${ARCHITECTURE_PATH} Layer 3b）
└── event_collector.*             # EventCollector Interface + DomainEvent
```

---

## Code Patterns

> See: `tech-stacks/${TECH_STACK}/handlers/system-event-then.patterns.md`
