# System-Command-Handler (System-Actor E2E Core)

## Trigger
When 語句描述**系統執行內部操作**（System Command）

**識別規則**:
- 動作主體是「系統」而非「用戶」
- 描述系統自動執行的內部流程
- 常見句型（非窮舉）：「系統為網站...配置」「系統為網站...安裝」「系統為網站...設定」

**通用判斷**: 如果 When 是系統自動執行的內部操作（不經過 HTTP API），就使用此 Handler

## Task
直接呼叫 Domain Service 方法（不經過 HTTP）

## Key Difference（與 User-Actor 的差異）
- **User-Actor Command**: 透過 HTTP API Endpoint 調用
- **System-Actor Command**: 直接呼叫 Domain Service 方法，不經過 HTTP 層

## E2E 特色
- 從共享上下文取得 Domain Service 實例
- 直接呼叫 Service 方法（不使用 HTTP）
- 使用錯誤捕獲機制處理業務異常（**必須將「尚未實作」錯誤轉為斷言失敗**）
- 將結果存入共享上下文的結果欄位，或將異常存入共享上下文的錯誤欄位
- Domain Events 自動收集到共享上下文的事件列表

---

## 實作流程

System-Command-Handler 的任務是**直接呼叫 Domain Service 執行系統內部操作**。

### 步驟

1. **從共享上下文取得對應的 Service 實例**
2. **準備參數**（從 Gherkin 語句提取）
3. **使用錯誤捕獲機制呼叫 Service 方法**
4. **成功時：儲存 result 到共享上下文的結果欄位，清空錯誤欄位**
5. **失敗時：儲存 exception 到共享上下文的錯誤欄位，清空結果欄位**
6. **不做任何 assert**（交給 Then 步驟驗證）

---

## 關鍵概念

### 1. 從共享上下文取得 Service
從測試共享上下文中取得預先初始化的 Domain Service 實例。

### 2. 錯誤捕獲執行模式
- 捕獲「尚未實作」錯誤，轉為斷言失敗（確保測試框架顯示 Failed 而非 Error）
- 捕獲業務異常，存入共享上下文的錯誤欄位
- 成功執行時，存入共享上下文的結果欄位

### 3. 不驗證結果
When 步驟只負責執行操作並儲存結果，不做任何驗證。驗證由 Then 步驟負責。

---

## Service 設計原則

### 每個 ES Command 對應一個 Service

依 Feature 群組放入子目錄，確保可擴展性。每個 System Command 對應一個獨立的 Service 類別。

### 統一 execute() 介面

所有 System-Actor Service 使用統一的 `execute()` 方法名，確保一致的調用模式。

### Port/Adapter Pattern

Domain Service 依賴 Port Interface（抽象介面），測試注入 Fake Implementation，生產環境注入 Real Implementation。

---

## Context Service 初始化

在測試場景開始前（before_scenario），初始化所有必要的：
1. **Repositories**（資料存取）
2. **External Service Fakes**（外部服務的假實作）
3. **Domain Services**（注入 repositories、fakes、event collector）

---

## Critical Rules

### R1: 不使用 HTTP
System-Actor 的 When 步驟直接呼叫 Service 方法，不經過 HTTP。

### R2: 使用錯誤捕獲包裹（排除「尚未實作」錯誤）
所有 Service 呼叫都必須用錯誤捕獲機制，將結果或異常存入共享上下文。**必須在捕獲一般異常之前，先捕獲「尚未實作」錯誤並轉為斷言失敗**，確保紅燈階段測試框架顯示 Failed（非 Error）。

### R3: 不在 When 中驗證
When 步驟只執行操作，不做任何 assert。

### R4: 從共享上下文取得 Service
不自己創建 Service instance，從共享上下文的服務容器取得。

### R5: Domain Events 自動收集
Service 內部透過 EventCollector 發送事件，自動收集到共享上下文的事件列表。

### R6: 「尚未實作」錯誤必須轉為斷言失敗
「尚未實作」錯誤代表功能尚未實作，不是業務邏輯的失敗。必須：
1. **不被一般異常捕獲**（否則失敗路徑意外通過）
2. **轉為斷言失敗**（確保測試框架顯示 **Failed** 而非 **Error**）

### R7: Service 方法命名
所有 System-Actor Service 使用 `execute()` 方法名（統一介面）。

---

## File Organization

步驟定義按照功能分組到子目錄：

```
${STEP_DEFINITIONS_DIR}/
└── system_commands/          # System-Actor Command Step Definitions
    ├── provision_infrastructure.*
    ├── install_wordpress.*
    ├── configure_wordpress.*
    └── configure_dns.*
```

---

## Code Patterns

> See: `tech-stacks/${TECH_STACK}/handlers/system-command.patterns.md`
