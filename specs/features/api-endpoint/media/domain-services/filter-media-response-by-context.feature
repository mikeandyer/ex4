Feature: FilterMediaResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 不支援的 context 值操作失敗
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統過濾媒體 "MEDIA-001" 回應欄位，context "invalid"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context parameter"

  Rule: 前置（參數）- edit context 需要 requesterId 為已認證用戶

    Example: 未認證用戶使用 edit context 操作失敗
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統過濾媒體 "MEDIA-001" 回應欄位，context "edit"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- edit context 需要 requesterId 為上傳者本人或 requesterRole 為 Editor 以上

    Example: 非上傳者的 Author 使用 edit context 操作失敗
      Given 系統中有用戶 "Carol"，角色 "AUTHOR"
      And 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統過濾媒體 "MEDIA-001" 回應欄位，context "edit"，requesterId "Carol"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳 rendered 欄位不含 raw

    Example: view context 回傳 title rendered 不含 raw
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，title "My Photo"，caption "A nice photo"，description "Detailed description"
      When 系統過濾媒體 "MEDIA-001" 回應欄位，context "view"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應包含 title.rendered 欄位
      And 查詢結果應包含 caption.rendered 欄位
      And 查詢結果應包含 description.rendered 欄位
      And 查詢結果不應包含 title.raw 欄位

  Rule: 後置（狀態）- edit context 回傳所有欄位含 raw

    Example: edit context 回傳含 raw 的完整欄位
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，title "My Photo"，caption "A nice photo"
      When 系統過濾媒體 "MEDIA-001" 回應欄位，context "edit"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應包含 title.raw 欄位
      And 查詢結果應包含 title.rendered 欄位
      And 查詢結果應包含 caption.raw 欄位
      And 查詢結果應包含 caption.rendered 欄位

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 不包含 description 與 comment_status
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統過濾媒體 "MEDIA-001" 回應欄位，context "embed"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應包含 id 欄位
      And 查詢結果應包含 date 欄位
      And 查詢結果應包含 slug 欄位
      And 查詢結果應包含 title 欄位
      And 查詢結果應包含 source_url 欄位
      And 查詢結果不應包含 description 欄位
      And 查詢結果不應包含 comment_status 欄位
