# 渲染區塊 (Rendered Blocks) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/rendered-blocks/

## Actor（角色）

| 角色 | 說明 | 渲染區塊相關能力 |
|------|------|-----------------|
| Administrator | 系統管理員 | 可渲染所有已註冊的動態區塊 |
| Editor | 編輯 | 可渲染所有已註冊的動態區塊 |
| Author | 作者 | 可渲染所有已註冊的動態區塊 |
| Contributor | 投稿者 | 可渲染所有已註冊的動態區塊 |
| Subscriber | 訂閱者 | 無法渲染區塊（無編輯能力） |
| 未認證用戶 | 訪客 | 無法渲染區塊 |

## Aggregate: RenderedBlock（渲染區塊聚合）

### 請求參數

| 參數 | 型別 | 必填 | 說明 |
|------|------|------|------|
| name | string (path) | Y | 已註冊的區塊名稱（如 core/latest-posts） |
| attributes | object | N | 區塊屬性物件 |
| post_id | integer | N | 提供渲染上下文的文章 ID |
| context | string | N | 回應上下文：view, edit（預設 view） |

### 回應欄位

| 欄位 | 型別 | 說明 |
|------|------|------|
| rendered | string | 渲染後的 HTML 輸出 |

## Commands（命令）

### RenderBlock 渲染區塊

- **端點**: `POST /wp/v2/block-renderer/{name}`
- **認證**: 必須
- **參數**:
  - name (路徑參數，必填): 已註冊的動態區塊名稱
  - attributes (選填): 區塊屬性 JSON 物件
  - post_id (選填): 提供渲染上下文的文章 ID
  - context (選填): view 或 edit
- **前置條件**:
  - 用戶已認證
  - 用戶具備編輯文章的能力（edit_posts）
  - name 對應的區塊必須已在系統中註冊
  - 該區塊必須為動態區塊（具有 render_callback）
  - 若提供 post_id，該文章必須存在
- **後置條件**:
  - 回傳區塊渲染後的 HTML 字串
  - rendered 欄位包含伺服器端渲染的完整 HTML

## 業務規則

### R1: 僅動態區塊可渲染
- 動態區塊（dynamic block）是指具有伺服器端 render_callback 的區塊
- 靜態區塊（static block）的輸出已包含在區塊標記中，不需要伺服器端渲染
- 嘗試渲染靜態區塊或未註冊區塊會回傳錯誤

### R2: 區塊名稱格式
- 區塊名稱格式為 namespace/block-name（如 core/latest-posts, core/archives）
- 必須為系統中已註冊的區塊

### R3: 屬性傳遞
- attributes 物件會傳遞給區塊的 render_callback
- 屬性會依區塊的 schema 進行驗證
- 未提供的屬性使用區塊定義的預設值

### R4: Post ID 上下文
- 部分動態區塊的渲染結果會依據所在文章而異
- post_id 參數讓區塊可在指定文章的上下文中渲染
- 例如：相關文章區塊需要知道當前文章才能產生正確結果

### R5: 認證要求
- 渲染區塊需要認證（至少需要 edit_posts 能力）
- 此端點主要用於區塊編輯器的即時預覽功能
