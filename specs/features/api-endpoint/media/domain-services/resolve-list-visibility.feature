Feature: ResolveListVisibility

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 為 edit 時用戶必須已認證

    Example: 未認證用戶使用 edit context 操作失敗
      When 系統決定媒體列表可見範圍，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- requestedStatus 為 trash 時用戶必須已認證

    Example: 未認證用戶查詢 trash 狀態操作失敗
      When 系統決定媒體列表可見範圍，requesterId 為匿名，requesterRole 為匿名，requestedStatus "trash"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 未認證用戶的可見狀態僅包含 inherit

    Example: 未認證用戶僅可見 inherit 狀態
      When 系統決定媒體列表可見範圍，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果的可見狀態應僅包含 "inherit"

  Rule: 後置（狀態）- Author 可篩選 trash 狀態但僅見自己的媒體

    Example: Author 查詢 trash 狀態僅見自己的媒體
      When 系統決定媒體列表可見範圍，requesterId "Alice"，requesterRole "AUTHOR"，requestedStatus "trash"
      Then 操作成功
      And 查詢結果應限定作者為 "Alice"

  Rule: 後置（狀態）- Editor 以上可見所有狀態的所有媒體

    Example: Editor 可見所有狀態的所有媒體
      When 系統決定媒體列表可見範圍，requesterId "Bob"，requesterRole "EDITOR"，requestedStatus "trash"
      Then 操作成功
      And 查詢結果不應限定作者

  Rule: 後置（狀態）- Author 使用 edit context 僅回傳自己的媒體

    Example: Author 使用 edit context 僅見自己的媒體
      When 系統決定媒體列表可見範圍，requesterId "Alice"，requesterRole "AUTHOR"，context "edit"
      Then 操作成功
      And 查詢結果應限定作者為 "Alice"

  Rule: 後置（狀態）- Editor 以上使用 edit context 可回傳所有媒體

    Example: Editor 使用 edit context 可見所有媒體
      When 系統決定媒體列表可見範圍，requesterId "Bob"，requesterRole "EDITOR"，context "edit"
      Then 操作成功
      And 查詢結果不應限定作者
