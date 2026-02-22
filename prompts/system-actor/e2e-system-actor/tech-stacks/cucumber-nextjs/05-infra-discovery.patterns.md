# 05 Infrastructure Tech Stack Discovery — Code Patterns (cucumber-js + Next.js)

> 本文件包含 05-System-Infrastructure-Tech-Stack-Discovery 的框架特定程式碼範例、工具命令與檔案路徑慣例。
> 核心方法論請參閱：`../../05-System-Infrastructure-Tech-Stack-Discovery.core.md`

---

## TypeScript / Node.js 特定技術選項範例

| Port | 可能的 Node.js/TypeScript 技術選項 |
|------|----------------------------------|
| MysqlPort | Testcontainers MySQL / mysql2 / Prisma + Cloud SQL connector |
| DockerPort | dockerode (`dockerode` package) / Kubernetes Client (`@kubernetes/client-node`) |
| InfrastructurePort | Pulumi TypeScript SDK / Terraform via child_process / AWS CDK |
| DNSPort | Cloudflare SDK (`cloudflare`) / AWS SDK v3 (`@aws-sdk/client-route-53`) / Google Cloud DNS |
| WordPressPort | WP-CLI via child_process / WordPress REST API via `fetch` / Docker exec via dockerode |

---

## Port Interface 展示格式

探索階段展示每個 Port Interface 時，使用以下格式：

```typescript
// ${SRC_DIR}/ports/<port-name>.ts
export interface <PortName> {
  methodA(arg1: string): Promise<boolean>;
  methodB(arg1: string, arg2: number): Promise<Record<string, unknown>>;
}
```

---

## `package.json` 參考

決策確定後，AI 應提案需要新增到 `${PACKAGE_JSON_PATH}` 的套件：

```json
{
  "dependencies": {
    "mysql2": "^3.7.0",
    "dockerode": "^4.0.0",
    "@kubernetes/client-node": "^0.21.0",
    "cloudflare": "^3.0.0"
  },
  "devDependencies": {
    "@testcontainers/mysql": "^10.0.0"
  }
}
```

---

## Fake Adapter 檔案路徑慣例

```
${HELPERS_DIR}/fake-*.ts
```

例如：
- `${HELPERS_DIR}/fake-mysql.ts` → `FakeMySQL`
- `${HELPERS_DIR}/fake-docker.ts` → `FakeDocker`
- `${HELPERS_DIR}/fake-infrastructure.ts` → `FakeInfrastructure`
- `${HELPERS_DIR}/fake-dns.ts` → `FakeDNS`
- `${HELPERS_DIR}/fake-wordpress.ts` → `FakeWordPress`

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
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
