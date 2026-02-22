Feature: ExecuteBlockRendering

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 區塊必須已通過驗證

    Example: 已驗證的動態區塊可執行渲染
      Given 系統中有已註冊動態區塊 "core/latest-posts"
      When 系統執行區塊渲染，blockName "core/latest-posts"
      Then 操作成功

  Rule: 前置（參數）- context 若提供必須為 view 或 edit

    Example: 無效的 context 值操作失敗
      Given 系統中有已註冊動態區塊 "core/latest-posts"
      When 系統執行區塊渲染，blockName "core/latest-posts"，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳結果應僅包含 rendered 欄位

    Example: 渲染結果回傳 rendered HTML 字串
      Given 系統中有已註冊動態區塊 "core/latest-posts"
      When 系統執行區塊渲染，blockName "core/latest-posts"
      Then 操作成功
      And 查詢結果應包含 rendered 欄位
      And 查詢結果的 rendered 不為空

  Rule: 後置（狀態）- 未提供 attributes 時應使用區塊定義中的預設值

    Example: 未提供 attributes 使用預設值渲染
      Given 系統中有已註冊動態區塊 "core/latest-posts"，預設 postsToShow 5
      When 系統執行區塊渲染，blockName "core/latest-posts"
      Then 操作成功
      And 查詢結果應包含 rendered 欄位

  Rule: 後置（狀態）- 提供 attributes 時應合併預設值與用戶提供值

    Example: 自訂 attributes 覆蓋預設值渲染
      Given 系統中有已註冊動態區塊 "core/latest-posts"，預設 postsToShow 5
      When 系統執行區塊渲染，blockName "core/latest-posts"，attributes postsToShow 3
      Then 操作成功
      And 查詢結果應包含 rendered 欄位

  Rule: 後置（狀態）- 若提供 postId 渲染過程中應設定文章上下文

    Example: 提供 postId 時在文章上下文中渲染
      Given 系統中有已註冊動態區塊 "core/latest-posts"
      And 系統中有文章 "POST-001"，作者 "Alice"，title "My Post"
      When 系統執行區塊渲染，blockName "core/latest-posts"，postId "POST-001"
      Then 操作成功
      And 查詢結果應包含 rendered 欄位

  Rule: 後置（狀態）- 渲染為唯讀計算操作不寫入資料庫

    Example: 渲染後無持久化狀態變更
      Given 系統中有已註冊動態區塊 "core/latest-posts"
      And 系統中有文章 "POST-001"，作者 "Alice"，title "My Post"，status "publish"
      When 系統執行區塊渲染，blockName "core/latest-posts"，postId "POST-001"
      Then 操作成功
      And 文章 "POST-001" 的 title 應為 "My Post"
      And 文章 "POST-001" 的 status 應為 "publish"
