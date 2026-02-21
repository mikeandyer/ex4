# 00 Pre-Flight Check — Code Patterns (behave-python)

> 對應核心文件：`00-Orchestrator-Pre-Flight-Check.core.md`

## 檔案路徑參考

```
app/services/**/*.py              ← Domain Services
app/api/**/*.py                   ← API Endpoints（@router.get, @router.post 等）
${HELPERS_DIR}/fake_*.py          ← Fake 實作
${ENVIRONMENT_PY_PATH}            ← Behave 環境設定（before_scenario）
```

## environment.py 接線檢查

確認 `before_scenario()` 中的接線是否完備：

```python
# ${ENVIRONMENT_PY_PATH} 中的 context.services 接線範例
context.services.start_deployment = StartDeploymentService(...)
context.services.provision_infrastructure = ProvisionInfrastructureService(...)

# context.external 的 Fake 實例化範例
context.external.infrastructure = FakeInfrastructure()
context.external.wordpress = FakeWordPress()

# context.repos 的 Repository 實例化範例
context.repos.website = WebsiteRepository(context.db_session)
```

## API Endpoint 檢查範例

```python
# 確認 router 裝飾器存在
@router.get("/api/v1/websites/{website_id}")
@router.post("/api/v1/websites")
```

## 測試執行指令

```bash
# 本階段不執行測試，僅做分析
# 以下指令供後續階段參考：
behave ${ORCHESTRATOR_FEATURE_DIR}/*.feature
```

## Fake 方法檢查範例

```python
# 確認 Fake 類別具有 Given 步驟需要的方法
class FakeInfrastructure(InfrastructurePort):
    def set_status(self, website_id: str, status: str) -> None:
        ...

class FakeWordPress(WordPressPort):
    def set_db_status(self, subdomain: str, status: str) -> None:
        ...
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
