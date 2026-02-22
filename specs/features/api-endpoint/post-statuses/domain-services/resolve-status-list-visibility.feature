Feature: ResolveStatusListVisibility

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 為 edit 時用戶必須已認證且具備編輯文章的能力

    Example: 未認證用戶使用 edit context 操作失敗
      When 系統解析文章狀態列表可見範圍，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 使用 edit context 操作失敗
      When 系統解析文章狀態列表可見範圍，requesterId "Eve"，requesterRole "SUBSCRIBER"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 未認證用戶的可見狀態應僅包含 public 為 true 的狀態

    Example: 未認證用戶僅可見 publish
      When 系統解析文章狀態列表可見範圍，requesterId 為匿名，requesterRole 為匿名，context "view"
      Then 操作成功
      And 查詢結果應有 1 筆
      And 查詢結果應包含 slug "publish"

  Rule: 後置（狀態）- Contributor 以上可見所有非內部狀態

    Example: Contributor 可見 publish、draft、pending、private、future、trash
      When 系統解析文章狀態列表可見範圍，requesterId "Dave"，requesterRole "CONTRIBUTOR"，context "view"
      Then 操作成功
      And 查詢結果應包含 slug "publish"
      And 查詢結果應包含 slug "draft"
      And 查詢結果應包含 slug "pending"
      And 查詢結果應包含 slug "private"
      And 查詢結果應包含 slug "future"
      And 查詢結果應包含 slug "trash"

    Example: Author 可見所有非內部狀態
      When 系統解析文章狀態列表可見範圍，requesterId "Alice"，requesterRole "AUTHOR"，context "view"
      Then 操作成功
      And 查詢結果應包含 slug "publish"
      And 查詢結果應包含 slug "draft"

    Example: Editor 可見所有非內部狀態
      When 系統解析文章狀態列表可見範圍，requesterId "Bob"，requesterRole "EDITOR"，context "view"
      Then 操作成功
      And 查詢結果應包含 slug "publish"
      And 查詢結果應包含 slug "draft"

  Rule: 後置（狀態）- 內部狀態在所有情況下均不可見

    Example: auto-draft 不出現在可見狀態中
      When 系統解析文章狀態列表可見範圍，requesterId "Bob"，requesterRole "EDITOR"，context "view"
      Then 操作成功
      And 查詢結果不應包含 slug "auto-draft"
