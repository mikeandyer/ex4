Feature: ResolveListVisibility

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 為 edit 時用戶必須已認證

    Example: 匿名用戶使用 edit context 操作失敗
      When 系統解析頁面列表可見範圍，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 未認證用戶的可見狀態僅包含 publish

    Example: 匿名用戶僅可見 publish 頁面
      When 系統解析頁面列表可見範圍，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果的可見狀態應僅包含 "publish"

  Rule: 後置（狀態）- Author 的可見狀態包含 publish 及自己的 draft、pending

    Example: Author 可見 publish 及自己的 draft、pending
      When 系統解析頁面列表可見範圍，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果的可見狀態應包含 "publish"
      And 查詢結果的可見狀態應包含 "draft"
      And 查詢結果的可見狀態應包含 "pending"

  Rule: 後置（狀態）- Editor 以上可見所有狀態

    Example: Editor 可篩選所有狀態
      When 系統解析頁面列表可見範圍，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果的可見狀態應包含 "publish"
      And 查詢結果的可見狀態應包含 "draft"
      And 查詢結果的可見狀態應包含 "pending"
      And 查詢結果的可見狀態應包含 "future"
      And 查詢結果的可見狀態應包含 "trash"
      And 查詢結果的可見狀態應包含 "private"

  Rule: 後置（狀態）- private 狀態需 Editor 以上

    Example: Author 不可見 private 狀態
      When 系統解析頁面列表可見範圍，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果的可見狀態不應包含 "private"

  Rule: 後置（狀態）- 匿名用戶指定篩選非 publish 狀態時操作失敗

    Example: 匿名用戶篩選 draft 狀態操作失敗
      When 系統解析頁面列表可見範圍，requesterId 為匿名，requesterRole 為匿名，requestedStatus "draft"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 後置（狀態）- Author 篩選他人未發布頁面時結果不包含他人的未發布頁面

    Example: Author 篩選 draft 時不包含他人的草稿
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      And 系統中有頁面 "PAGE-002"，作者 "Bob"，status "draft"
      When 系統解析頁面列表可見範圍，requesterId "Alice"，requesterRole "AUTHOR"，requestedStatus "draft"
      Then 操作成功
      And 查詢結果不應包含他人的未發布頁面
