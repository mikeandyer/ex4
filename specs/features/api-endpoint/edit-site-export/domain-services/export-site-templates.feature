Feature: ExportSiteTemplates

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Charlie | AUTHOR        |
      | Dave    | CONTRIBUTOR   |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統匯出區塊模板，requesterId 為匿名，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Administrator

    Example: Editor 無法匯出模板
      When 系統匯出區塊模板，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "not allowed to export templates and template parts"

    Example: Author 無法匯出模板
      When 系統匯出區塊模板，requesterId "Charlie"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "not allowed to export templates and template parts"

    Example: Contributor 無法匯出模板
      When 系統匯出區塊模板，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "not allowed to export templates and template parts"

    Example: Subscriber 無法匯出模板
      When 系統匯出區塊模板，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "not allowed to export templates and template parts"

  Rule: 前置（參數）- 此為無參數操作

    Example: 無額外參數時操作可進行
      When 系統匯出區塊模板，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 系統收集所有區塊模板與模板組件打包為 ZIP 壓縮檔

    Example: 匯出包含 templates 和 parts 目錄
      Given 系統中有以下區塊模板：
        | slug       | type     |
        | index      | template |
        | header     | part     |
      When 系統匯出區塊模板，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 ZIP 應包含 "templates/" 目錄
      And 查詢結果的 ZIP 應包含 "parts/" 目錄

  Rule: 後置（狀態）- 回應 Content-Type 為 application/zip

    Example: 回應格式為 ZIP
      When 系統匯出區塊模板，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 content_type 應為 "application/zip"

  Rule: 後置（狀態）- 回應 Content-Disposition 為 attachment 且檔名包含佈景主題名稱

    Example: 回應附件標頭包含佈景主題名稱
      Given 當前啟用的佈景主題名稱為 "twentytwentyfive"
      When 系統匯出區塊模板，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 content_disposition 應包含 "attachment"
      And 查詢結果的 content_disposition 應包含 "twentytwentyfive"

  Rule: 後置（狀態）- ZIP 生成過程發生內部錯誤時操作失敗

    Example: ZIP 生成失敗
      Given 系統 ZIP 生成功能發生內部錯誤
      When 系統匯出區塊模板，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "export generation failed"
