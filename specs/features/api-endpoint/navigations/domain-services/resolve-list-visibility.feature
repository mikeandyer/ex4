Feature: ResolveListVisibility

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | EDITOR     |
      | Bob   | AUTHOR     |
      | Eve   | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 為 edit 時用戶必須已認證

    Example: 匿名用戶使用 edit context 操作失敗
      When 系統解析導航列表可見範圍，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- requested_status 為非 publish 狀態時用戶必須已認證且為 Editor 以上

    Example: 匿名用戶篩選 draft 狀態操作失敗
      When 系統解析導航列表可見範圍，requesterId 為匿名，requesterRole 為匿名，requestedStatus "draft"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Author 篩選 draft 狀態操作失敗
      When 系統解析導航列表可見範圍，requesterId "Bob"，requesterRole "AUTHOR"，requestedStatus "draft"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 未認證用戶的可見狀態僅包含 publish

    Example: 匿名用戶僅可見 publish 導航
      When 系統解析導航列表可見範圍，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果的可見狀態應僅包含 "publish"

  Rule: 後置（狀態）- Editor 以上可篩選 draft、private、trash 等狀態

    Example: Editor 可篩選所有狀態
      When 系統解析導航列表可見範圍，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果的可見狀態應包含 "publish"
      And 查詢結果的可見狀態應包含 "draft"
      And 查詢結果的可見狀態應包含 "private"
      And 查詢結果的可見狀態應包含 "trash"
