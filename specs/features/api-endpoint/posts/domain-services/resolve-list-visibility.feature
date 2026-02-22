Feature: ResolveListVisibility

  Background:
    Given 系統中有以下用戶：
      | name   | role   |
      | Alice  | AUTHOR |
      | Bob    | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 為 edit 時用戶必須已認證

    Example: 未認證用戶使用 edit context 應失敗
      When 系統解析文章列表可見狀態，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 未認證用戶的可見狀態僅包含 publish

    Example: 未認證用戶可見狀態僅 publish
      When 系統解析文章列表可見狀態，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 可見狀態集合應包含 "publish"
      And 可見狀態集合不應包含 "draft"
      And 可見狀態集合不應包含 "private"

  Rule: 後置（狀態）- Author 的可見狀態包含 publish 及自己的 draft、pending

    Example: Author 可見狀態包含 publish、draft、pending
      When 系統解析文章列表可見狀態，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 可見狀態集合應包含 "publish"
      And 可見狀態集合應包含 "draft"
      And 可見狀態集合應包含 "pending"

  Rule: 後置（狀態）- Editor 以上的可見狀態包含所有狀態

    Example: Editor 可見狀態包含所有狀態
      When 系統解析文章列表可見狀態，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
      And 可見狀態集合應包含 "publish"
      And 可見狀態集合應包含 "draft"
      And 可見狀態集合應包含 "pending"
      And 可見狀態集合應包含 "future"
      And 可見狀態集合應包含 "trash"
      And 可見狀態集合應包含 "private"

  Rule: 後置（狀態）- 匿名用戶指定篩選非 publish 狀態時操作失敗

    Example: 匿名用戶篩選 draft 應失敗
      When 系統解析文章列表可見狀態，requesterId 為匿名，requesterRole 為匿名，requestedStatus "draft"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"
