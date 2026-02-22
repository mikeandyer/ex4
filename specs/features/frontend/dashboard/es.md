# Event Storming — Dashboard (WP Admin Home Overview)

> Domain: `frontend/dashboard`
> Feature dir: `specs/features/frontend/dashboard/`
> Generated: 2026-02-21

---

## Item 總覽

| # | ID | 型別 | API |
|---|-----|------|-----|
| 1 | `SaveQuickDraft` | User Interaction | `POST /api/posts` |
| 2 | `DismissWelcomePanel` | User Interaction | 無（localStorage） |
| 3 | `ApproveCommentFromDashboard` | User Interaction | `PATCH /api/comments/{id}` |
| 4 | `TrashCommentFromDashboard` | User Interaction | `DELETE /api/comments/{id}` |
| 5 | `MarkCommentAsSpamFromDashboard` | User Interaction | `PATCH /api/comments/{id}` |
| 6 | `NavigateFromAtAGlance` | User Interaction | 無（前端 router） |
| 7 | `DashboardHome` | Page View | `GET /api/posts`, `GET /api/pages`, `GET /api/comments`, `GET /api/users` |

---

## 詳細規格

### 1. `SaveQuickDraft`

- **型別**: User Interaction
- **小工具**: Quick Draft
- **觸發**: 點擊「儲存草稿」按鈕
- **前置條件**: Quick Draft 小工具已顯示
- **API**: `POST /api/posts`
- **角色**: Contributor+

**行為規則**:

| 情況 | 行為 |
|------|------|
| 標題有值（內容可空） | 正常送出，建立草稿 |
| 標題空、有內容 | 標題自動設為 `"(無標題)"`，送出建立草稿 |
| 標題與內容皆空 | 顯示 inline 提示「請輸入標題或內容」，**不送出** API |

**後置狀態**: 草稿建立成功 → 表單清空 → 顯示「草稿已儲存」確認訊息

---

### 2. `DismissWelcomePanel`

- **型別**: User Interaction
- **小工具**: Welcome Panel
- **觸發**: 點擊 Welcome Panel 右上角「×」關閉按鈕
- **前置條件**: Welcome Panel 顯示中（首次登入或 localStorage 未記錄已關閉）
- **API**: 無
- **角色**: 任何已登入用戶

**持久化**: `localStorage`（純前端，不跨裝置）

**後置狀態**: Welcome Panel 立即從頁面消失；localStorage 記錄偏好，之後重新進入 Dashboard 不再顯示

---

### 3. `ApproveCommentFromDashboard`

- **型別**: User Interaction
- **小工具**: Recent Comments
- **觸發**: 點擊留言列表中的「核准」動作
- **前置條件**: 留言小工具顯示 pending 狀態的留言
- **API**: `PATCH /api/comments/{id}` → `{ "status": "approve" }`
- **角色**: Editor+

**後置狀態**: 留言狀態變為 approved，從 pending 清單中移除

---

### 4. `TrashCommentFromDashboard`

- **型別**: User Interaction
- **小工具**: Recent Comments
- **觸發**: 點擊留言列表中的「移至垃圾桶」動作
- **前置條件**: 留言存在且狀態非 trash
- **API**: `DELETE /api/comments/{id}?force=false`
- **角色**: Editor+

**後置狀態**: 留言從小工具清單消失，狀態變為 trash

---

### 5. `MarkCommentAsSpamFromDashboard`

- **型別**: User Interaction
- **小工具**: Recent Comments
- **觸發**: 點擊留言列表中的「標記為垃圾」動作
- **前置條件**: 留言存在且狀態非 spam
- **API**: `PATCH /api/comments/{id}` → `{ "status": "spam" }`
- **角色**: Editor+

**後置狀態**: 留言從小工具清單消失，狀態變為 spam

---

### 6. `NavigateFromAtAGlance`

- **型別**: User Interaction
- **小工具**: At a Glance
- **觸發**: 點擊統計連結
- **前置條件**: Dashboard 已載入，At a Glance 統計數字已顯示
- **API**: 無（純前端 router 導航）
- **角色**: 任何已登入用戶

**可點擊統計項目**:

| 統計項目 | 導向頁面 |
|----------|----------|
| 文章數 | Posts 列表 |
| 頁面數 | Pages 列表 |
| 留言數 | Comments 列表 |

---

### 7. `DashboardHome`

- **型別**: Page View
- **觸發**: 導航至 `/admin` 或 `/admin/dashboard`
- **前置條件**: 用戶已登入
- **角色**: 任何已登入用戶

**API 呼叫策略**: 各小工具**獨立非同步載入**（skeleton UI，各自完成後顯示）

| 小工具 | API | 備註 |
|--------|-----|------|
| At a Glance | `GET /api/posts`, `GET /api/pages`, `GET /api/comments`, `GET /api/users` | 取各資源總數 |
| Recent Comments | `GET /api/comments?status=pending` | 僅顯示 pending |
| Quick Draft | 無 | 純表單，無需預載 |
| Welcome Panel | 無 | 依 localStorage 決定是否顯示 |

**後置狀態**: 頁面顯示全部 Dashboard 小工具，各小工具依各自 API 回應完成後填入資料
