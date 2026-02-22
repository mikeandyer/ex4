# 00 Pre-Flight Check — Code Patterns (cucumber-nextjs)

> 對應核心文件：`00-Orchestrator-Pre-Flight-Check.core.md`

## 檔案路徑參考

```
${SRC_DIR}/services/**/*.ts        ← Domain Services（見 ${ARCHITECTURE_PATH}）
${SRC_DIR}/usecases/**/*.ts        ← UseCases（紅燈階段建立）
${STEP_DEFINITIONS_DIR}/orchestrator/ ← Orchestrator Step Definitions
```

## 檢查指令

### Domain Service 存在性

```bash
# 檢查 mapping.md 中列出的 Domain Services 是否存在
ls ${SRC_DIR}/services/list-application-passwords.ts
ls ${SRC_DIR}/services/create-application-password.ts
# ... 依 mapping.md 列出
```

### Orchestrator Feature Files 存在性

```bash
# 檢查 Feature Files 是否存在
ls specs/features/api-endpoint/{resource}/orchestrator/*.feature
```

### UseCase 不存在（預期）

```bash
# 確認 UseCase 尚未建立
ls ${SRC_DIR}/usecases/{usecase-name}.ts 2>/dev/null && echo "WARNING: already exists" || echo "OK: not yet created"
```

### 既有 Step Definitions

```bash
# 掃描既有步驟
find ${STEP_DEFINITIONS_DIR}/orchestrator -type f -name "*.ts" 2>/dev/null
```

## 測試指令

```bash
# Orchestrator 測試（確認環境可執行）
npx cucumber-js specs/features/api-endpoint/{resource}/orchestrator/ --tags "not @ignore" --dry-run
```
