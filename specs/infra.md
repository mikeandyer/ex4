# Infrastructure Tech Stack Decision

> 此文件由 05-Infrastructure-Tech-Stack-Discovery 產出。
> 06-System-Real-Adapter 階段讀取此文件，按照決策實作 Real Adapter。
> 每當新的子系統需要 Real Adapter 時，重新執行 05 更新此文件。

## 決策日期
2026-02-16

## 決策摘要

| Port | Adapter | 技術 | 測試環境 | 生命週期 | 子系統 |
|------|---------|------|---------|---------|--------|
| MysqlPort | real | Testcontainers MySQL 8.0 + PyMySQL | Testcontainers | per-session | install-wordpress |
| DockerPort | real | Docker SDK for Python | 本機 Docker Engine | per-session | install-wordpress |
| DNSPort | real | cloudflare Python SDK | Real Cloudflare API | external | configure-dns |
| NginxPort | real | Docker SDK + volume mount | Testcontainers Nginx | per-session | configure-dns |
| HttpHealthCheckPort | real | httpx | Real HTTP request | external | configure-dns |
| StripePort | real | stripe Python SDK >= 7.0 | Stripe Test Mode (sk_test_*) | external | billing |
| InfrastructurePort | fake | — | — | — | — |
| WordPressPort | fake | — | — | — | — |

## Port 詳細決策

### MysqlPort
- **Adapter**: real
- **子系統**: install-wordpress
- **技術**: Testcontainers MySQL 8.0 + PyMySQL
- **Python 套件**: `PyMySQL>=1.1.0`, `testcontainers[mysql]>=3.7.0`
- **測試環境**: Testcontainers 自動啟動 MySQL 容器
- **連線資訊**: Testcontainers 自動提供 (host, port, root_password)
- **生命週期**: per-session（before_all 啟動，after_all 關閉）
- **Setup**: `MySqlContainer("mysql:8.0").start()`
- **Teardown**: `container.stop()`
- **Cleanup (per-scenario)**: `DROP DATABASE IF EXISTS`, `DROP USER IF EXISTS`
- **網路備註**: Host 透過 `localhost:{mapped_port}` 連線
- **測試用方法**:
  - `set_available(bool)` — 模擬 MySQL 不可用（`_available_override` 旗標）
  - `cleanup()` — 刪除場景中建立的資料庫與帳號，重設 override 旗標

### DockerPort
- **Adapter**: real
- **子系統**: install-wordpress
- **技術**: Docker SDK for Python (docker-py)
- **Python 套件**: `docker>=7.0.0`
- **測試環境**: 本機 Docker Engine（開發者機器已安裝 Docker Desktop）
- **連線資訊**: `docker.from_env()`（自動偵測本機 Docker）
- **生命週期**: per-session（Docker Engine 本身是外部管理，Adapter 實例 per-scenario 建立）
- **Setup**: 無（Docker Engine 已在運行）
- **Teardown**: 無
- **Cleanup (per-scenario)**: `container.stop()` + `container.remove(force=True)`
- **網路備註**: WordPress 容器透過 `host.docker.internal:{mysql_mapped_port}` 連線到 MySQL
- **測試用方法**:
  - `set_available(bool)` — 模擬 Docker 不可用（`_available_override` 旗標）
  - `cleanup()` — 停止並移除場景中建立的容器，重設 override 旗標

### DNSPort
- **Adapter**: real
- **子系統**: configure-dns
- **技術**: cloudflare Python SDK (`pip install cloudflare`)
- **Python 套件**: `cloudflare>=3.0.0`
- **測試環境**: Real Cloudflare API（用測試用 zone / subdomain prefix，測試後 cleanup 刪除記錄）
- **連線資訊**: 環境變數（`.env` + `python-dotenv`），來源：Google Secret Manager（`gcloud secrets`）
  - `CLOUDFLARE_API_KEY` — Global API Key（或 `CLOUDFLARE_API_TOKEN`，二擇一）
  - `CLOUDFLARE_API_EMAIL` — Cloudflare 帳號 Email（搭配 Global API Key 使用）
  - `CLOUDFLARE_ZONE_ID` — DNS Zone ID
  - `CLOUDFLARE_TUNNEL_ID` — Tunnel ID（CNAME target: `{CLOUDFLARE_TUNNEL_ID}.cfargotunnel.com`）
  - `BASE_DOMAIN` — 基礎網域（`cloubadev.com`）
- **生命週期**: external（Cloudflare API 是雲端服務，不需要 setup/teardown）
- **Setup**: 無（API 永遠在線）
- **Teardown**: 無
- **Cleanup (per-scenario)**: 刪除場景中建立的 DNS 記錄（透過 Cloudflare API delete）
- **網路備註**: 直接透過 HTTPS 連線到 `api.cloudflare.com`，無容器間通訊問題
- **測試用方法**:
  - `set_auth_status(bool)` — 模擬認證失敗（`_auth_override` 旗標）
  - `set_tunnel_available(bool)` — 模擬 Tunnel 不可用（`_tunnel_override` 旗標）
  - `add_existing_record(subdomain)` — 預設已存在的 DNS 記錄
  - `cleanup()` — 刪除場景中建立的記錄，重設 override 旗標

### NginxPort
- **Adapter**: real
- **子系統**: configure-dns
- **技術**: Docker SDK + volume mount
  - 透過 Docker SDK 檢查 Nginx 容器狀態（`is_available`）
  - 透過 volume mount 寫入 `.conf` 設定檔（`create_route`）
  - 透過 `docker exec` 執行 `nginx -s reload`（使設定生效）
  - 透過檔案系統檢查 `.conf` 是否存在（`route_exists`）
- **Python 套件**: `docker>=7.0.0`（已安裝）
- **測試環境**: Testcontainers 啟動 Nginx 容器（`nginx:latest`），自動管理生命週期
- **連線資訊**: Testcontainers 自動提供（container ID、mapped port）
- **生命週期**: per-session（before_all 啟動 Nginx Testcontainer，after_all 關閉）
- **Setup**: `DockerContainer("nginx:latest").start()`，掛載 temp dir 到 `/etc/nginx/conf.d/`
- **Teardown**: `container.stop()`
- **Cleanup (per-scenario)**: 刪除場景中建立的 `.conf` 檔案，執行 `nginx -s reload`，重設 override 旗標
- **網路備註**: Nginx Testcontainer 監聽 port 80，mapped 到 Host 的隨機 port；WordPress 容器透過 `host.docker.internal:{wordpress_container_port}` 被 Nginx proxy_pass
- **測試用方法**:
  - `set_available(bool)` — 模擬 Nginx 不可用（`_available_override` 旗標）
  - `add_existing_route(subdomain)` — 預設已存在的路由
  - `cleanup()` — 刪除場景中建立的 `.conf` 檔案，reload Nginx，重設 override 旗標

### HttpHealthCheckPort
- **Adapter**: real
- **子系統**: configure-dns
- **技術**: httpx
- **Python 套件**: `httpx>=0.27.0`
- **測試環境**: Real HTTP request（直接對已運行的 WordPress URL 發送 HTTP GET，驗證完整鏈路）
- **連線資訊**: 無需額外連線資訊，URL 由 VerifyDNSAccessService 從 Website.wordpress_url 取得
- **生命週期**: external（無需 setup/teardown，httpx.Client 隨用隨建）
- **Setup**: 無
- **Teardown**: 無
- **Cleanup (per-scenario)**: 無資源需要清理，僅重設 override 旗標
- **網路備註**: 直接透過 HTTPS 連線到 WordPress URL（經由 DNS → Cloudflare Tunnel → Nginx → WordPress 容器）
- **測試用方法**:
  - `set_status_for_url(url, status_code)` — 模擬特定 URL 回應非 200（`_status_override` 旗標，覆蓋真實 HTTP 請求）
  - `set_wp_marker_for_url(url, contains)` — 模擬回應不包含 WordPress 特徵標記（`_wp_marker_override` 旗標）
  - `cleanup()` — 重設 override 旗標

### StripePort
- **Adapter**: real
- **子系統**: billing
- **技術**: stripe Python SDK (official `stripe` package)
- **Python 套件**: `stripe>=7.0.0`
- **測試環境**: Stripe Test Mode（使用 `sk_test_*` API keys 連接 Stripe 測試伺服器）
- **連線資訊**: 環境變數（`.env` + `python-dotenv`）
  - `STRIPE_SECRET_KEY` — Stripe Secret Key（Test Mode: `sk_test_...`）
  - `STRIPE_WEBHOOK_SECRET` — Webhook signing secret（Test Mode: `whsec_...`）
- **生命週期**: external（Stripe API 是雲端服務，不需要 setup/teardown）
- **Setup**: 無（API 永遠在線）
- **Teardown**: 無
- **Cleanup (per-scenario)**: 無資源需要清理，僅重設 override 旗標
- **網路備註**: 直接透過 HTTPS 連線到 `api.stripe.com`，無容器間通訊問題
- **測試用方法**:
  - `set_available(bool)` — 模擬 Stripe 不可用（`_available_override` 旗標，當 False 時所有 API 呼叫拋出例外）
  - `cleanup()` — 重設 override 旗標

### InfrastructurePort
- **Adapter**: fake
- **備註**: 尚未決定 Real Adapter 技術

### WordPressPort
- **Adapter**: fake
- **備註**: 尚未決定 Real Adapter 技術
