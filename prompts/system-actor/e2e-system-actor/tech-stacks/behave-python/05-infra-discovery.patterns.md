# 05 Infrastructure Tech Stack Discovery — Code Patterns (Behave + Python)

> 本文件包含 05-System-Infrastructure-Tech-Stack-Discovery 的框架特定程式碼範例、工具命令與檔案路徑慣例。
> 核心方法論請參閱：`../../05-System-Infrastructure-Tech-Stack-Discovery.core.md`

---

## Python 特定技術選項範例

| Port | 可能的 Python 技術選項 |
|------|----------------------|
| MysqlPort | Testcontainers MySQL / PyMySQL / SQLAlchemy + Cloud SQL connector |
| DockerPort | Docker SDK for Python (`docker` package) / Kubernetes Python Client |
| InfrastructurePort | Terraform via subprocess / Pulumi Python SDK / Ansible Runner |
| DNSPort | Cloudflare Python SDK / boto3 (Route 53) / google-cloud-dns |
| WordPressPort | WP-CLI via subprocess / REST API via `requests` / Docker exec via Docker SDK |

---

## Port Interface ABC 展示格式

探索階段展示每個 Port Interface 時，使用以下格式：

```python
# ${SRC_DIR}/ports/<port_name>.py
class <PortName>(ABC):
    @abstractmethod
    def method_a(self, arg1: str) -> bool: ...

    @abstractmethod
    def method_b(self, arg1: str, arg2: int) -> dict: ...
```

---

## `requirements.txt` 參考

決策確定後，AI 應提案需要新增到 `${REQUIREMENTS_TXT_PATH}` 的套件：

```
# Real Adapter 套件（由 05 階段決策）
testcontainers[mysql]>=3.7.0
pymysql>=1.1.0
docker>=7.0.0
kubernetes>=28.1.0
```

---

## Fake Adapter 檔案路徑慣例

```
${HELPERS_DIR}/fake_*.py
```

例如：
- `${HELPERS_DIR}/fake_mysql.py` → `FakeMySQL`
- `${HELPERS_DIR}/fake_docker.py` → `FakeDocker`
- `${HELPERS_DIR}/fake_infrastructure.py` → `FakeInfrastructure`
- `${HELPERS_DIR}/fake_dns.py` → `FakeDNS`
- `${HELPERS_DIR}/fake_wordpress.py` → `FakeWordPress`

### Fake Adapter 命名慣例

| Port Interface | Fake 類別名稱 |
|---------------|--------------|
| MysqlPort | FakeMySQL |
| DockerPort | FakeDocker |
| InfrastructurePort | FakeInfrastructure |
| DNSPort | FakeDNS |
| WordPressPort | FakeWordPress |

---

## 測試命令

```bash
# 確認 Fake 模式所有測試通過（探索前的健康檢查）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
