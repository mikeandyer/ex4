# API UseCase Wiring — 將 route.ts 接線至 UseCase

## 目標

API-Actor 的 03-Green-Light 階段已實作 route.ts 並通過所有測試。本階段：

**將 route.ts 的內部實作替換為 UseCase 呼叫，然後重新執行所有 API 測試確認仍然通過。**

```
Before (03-Green-Light):
  route.ts → 直接實作業務邏輯 / 直接呼叫 Domain Services

After (本階段):
  route.ts → UseCase.execute() → Domain Services
```

---

## 前置條件 — GO / NO-GO 檢查

執行以下檢查，**全部 GO 才可繼續**，任一 NO-GO 則停止並說明原因。

| # | 檢查項目 | 判定方式 | GO | NO-GO |
|---|---------|---------|-----|-------|
| 1 | API 測試全部通過（綠燈） | 執行 `${TEST_CMD}`，所有非 `@ignore` 測試通過 | ✅ 全數通過 | ❌ 有失敗 → 先回 03-Green-Light 或 04-Refactoring 修正 |
| 2 | UseCase 已由 UseCase-Actor 建立並通過測試 | 檢查 `${SRC_DIR}/usecases/<usecase-name>.ts` 存在且已實作（非骨架） | ✅ 存在且已實作（UseCase-Actor 綠燈已通過） | ❌ 不存在或仍為骨架 → 先由 UseCase-Actor 完成 |

```
判定結果：
  全部 GO   → 進入 Step 1
  任一 NO-GO → ⛔ 停止，輸出未滿足的項目與修正指引
```

---

## 執行流程

### Step 1：備份當前 route.ts 行為

記錄當前 route.ts 的測試結果作為基線：

```bash
${TEST_CMD}
# 記錄：N 個 Scenario 通過，0 個失敗
```

### Step 2：修改 route.ts — 接線至 UseCase

將 route.ts 中的直接業務邏輯替換為 UseCase 呼叫。

**修改前**（直接實作）：

```typescript
export async function GET(request: NextRequest) {
  // 直接呼叫 Domain Service 或直接實作業務邏輯
  const service = new ListApplicationPasswordsService(repository);
  const result = await service.execute(params);
  return NextResponse.json(result);
}
```

**修改後**（透過 UseCase）：

```typescript
import { ListApplicationPasswordsUseCase } from '@/usecases/list-application-passwords';
import { ListApplicationPasswordsService } from '@/services/list-application-passwords';

export async function GET(request: NextRequest) {
  const params = parseRequestParams(request);

  // 透過 UseCase（注入真實 Domain Services）
  const useCase = new ListApplicationPasswordsUseCase({
    listApplicationPasswordsService: new ListApplicationPasswordsService(/* real deps */),
  });

  const result = await useCase.execute(params);
  return NextResponse.json(result);
}
```

**修改原則**：

1. **route.ts 只做三件事**：
   - 解析 HTTP 請求（request → params）
   - 呼叫 UseCase（params → result）
   - 格式化 HTTP 回應（result → response）

2. **DI 建構**：在 route handler 中建構 UseCase，注入真實 Domain Services

3. **錯誤映射**：Domain 錯誤轉換為 HTTP 狀態碼

```typescript
function handleError(error: unknown) {
  if (error instanceof PermissionError) return NextResponse.json({ message: error.message }, { status: 403 });
  if (error instanceof NotFoundError) return NextResponse.json({ message: error.message }, { status: 404 });
  if (error instanceof ValidationError) return NextResponse.json({ message: error.message }, { status: 400 });
  return NextResponse.json({ message: 'Internal Server Error' }, { status: 500 });
}
```

### Step 3：重新執行該資源的 API 測試

```bash
${TEST_CMD}  # 只執行本次接線的 resource feature
```

**預期結果**：該資源的所有 Scenario 仍然通過（綠燈）。

**為何只跑該資源？** 本階段只修改單一 route.ts（C2），且 DI 在 route handler 內建構、無全域單例（C3），因此不可能影響其他資源的行為。只跑該資源的測試即可確認接線正確，同時加快 Step 4 的 trial-and-error 迭代速度。

### Step 4：Trial-and-Error 修正

若有測試失敗，逐一修正：

| 問題 | 原因 | 修正 |
|------|------|------|
| HTTP 500 | UseCase 內部錯誤 | 檢查 DI 注入是否正確 |
| 回應欄位不同 | UseCase 回傳格式與原實作不同 | 調整 route.ts 的回應格式化 |
| 參數不匹配 | route.ts 傳給 UseCase 的參數格式不對 | 修正 parseRequestParams |
| 錯誤狀態碼不同 | UseCase 拋出的錯誤類型不同 | 更新 handleError 映射 |

```
修正循環：
1. 執行該資源的測試 → 看失敗的 Scenario
2. 分析原因（DI？參數？回應格式？錯誤映射？）
3. 修正 route.ts（不修改 UseCase 或 Domain Services）
4. 重新執行該資源的測試
5. 重複直到該資源全部通過
```

### Step 5：驗收

該資源的 API 測試已通過後，**詢問用戶是否執行完整回歸測試**：

```
詢問用戶：
  「該資源的 API 測試已全數通過。是否執行完整回歸測試（跑所有 API feature）？」
  - 選項 A：執行完整回歸測試（建議於最後一個資源接線完成時執行）
  - 選項 B：跳過，僅以該資源測試結果作為驗收
```

**選項 A — 完整回歸測試**：

```bash
${FULL_TEST_CMD}  # 執行所有 API feature

✅ 所有 Scenario 通過
✅ route.ts 現在透過 UseCase 呼叫 Domain Services
✅ 行為與修改前完全一致（測試結果相同）
```

**選項 B — 僅該資源驗收**：

```bash
✅ 該資源所有 Scenario 通過
✅ route.ts 現在透過 UseCase 呼叫 Domain Services
✅ 該資源行為與修改前一致
```

---

## 修改範圍

**可修改**：
- `${SRC_DIR}/app/api/<resource>/route.ts` — 替換內部實作為 UseCase 呼叫

**不可修改**：
- `${SRC_DIR}/usecases/` — UseCase（由 UseCase-Actor 負責）
- `${SRC_DIR}/services/` — Domain Services（由 System-Actor 負責）
- Step Definitions — 既有測試不應改動
- Feature Files — 既有規格不應改動

---

## 核心約束

### C1：行為不變
接線後所有既有 API 測試必須仍然通過。不允許「先 break 再修」。

### C2：只修改 route.ts
本階段只修改 route.ts 的內部實作。UseCase 和 Domain Services 不動。

### C3：DI 在 route handler 中建構
UseCase 的依賴注入在 route handler 函式內完成，不使用全域單例。

### C4：完整錯誤映射
route.ts 必須將 Domain 錯誤正確映射為 HTTP 狀態碼。

### C5：直接執行測試
每次修改後直接執行測試，不詢問用戶。

---

## 完成條件

```
UseCase Wiring 完成：
- route.ts 已接線至 UseCase
- 所有既有 API 測試通過（行為不變）
- route.ts 只做：解析請求 → 呼叫 UseCase → 格式化回應

完整呼叫鏈已建立：
  HTTP Request → route.ts → UseCase → Domain Service(s) → DB → HTTP Response
```

---

**文件建立日期**：2026-02-22
**文件版本**：API UseCase Wiring Version 1.0
**前置階段**：API-Actor 03-Green-Light（綠燈）+ UseCase-Actor 03-Green-Light（UseCase 已實作）
