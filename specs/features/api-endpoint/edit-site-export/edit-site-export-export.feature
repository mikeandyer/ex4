Feature: 匯出區塊模板與模板組件
  作為系統管理員
  我想要將區塊模板與模板組件匯出為 ZIP 檔案
  以便備份或遷移網站的區塊模板設計

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-edit-site-export-controller.php

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法匯出模板
      When 未認證用戶匯出區塊模板
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 用戶需具備 export 能力（僅 Administrator）

    Example: Subscriber 無法匯出模板
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 匯出區塊模板
      Then 操作失敗
      And 錯誤訊息應為 "not allowed to export templates and template parts"

    Example: Contributor 無法匯出模板
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 匯出區塊模板
      Then 操作失敗
      And 錯誤訊息應為 "not allowed to export templates and template parts"

    Example: Author 無法匯出模板
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      When 用戶 "Charlie" 匯出區塊模板
      Then 操作失敗
      And 錯誤訊息應為 "not allowed to export templates and template parts"

    Example: Editor 無法匯出模板
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 匯出區塊模板
      Then 操作失敗
      And 錯誤訊息應為 "not allowed to export templates and template parts"

  Rule: 前置（權限）- Administrator 可匯出模板

    Example: Administrator 可匯出模板
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 匯出區塊模板
      Then 操作成功

  # ==========================================================
  # 權限錯誤訊息
  # ==========================================================

  Rule: 前置（錯誤訊息）- 無權限時回傳具體錯誤說明

    Example: 無權限用戶收到具體錯誤訊息
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 匯出區塊模板
      Then 操作失敗
      And 錯誤訊息應為 "not allowed to export templates and template parts"

  # ==========================================================
  # 回應格式
  # ==========================================================

  Rule: 後置（回應格式）- 成功匯出回傳 ZIP 檔案

    Example: 回應的 Content-Type 為 application/zip
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 匯出區塊模板
      Then 操作成功
      And 回應的 Content-Type 應為 "application/zip"

    Example: 回應包含 Content-Disposition 附件標頭與佈景主題名稱
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 目前啟用的佈景主題為 "twentytwentyfive"
      When 用戶 "Admin" 匯出區塊模板
      Then 操作成功
      And 回應的 Content-Disposition 應包含 "attachment"
      And 回應的 Content-Disposition 應包含佈景主題名稱 "twentytwentyfive"

    Example: 回應內容為二進位 ZIP 資料
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 匯出區塊模板
      Then 操作成功
      And 回應內容應為有效的 ZIP 檔案

  # ==========================================================
  # ZIP 內容
  # ==========================================================

  Rule: 後置（ZIP 內容）- ZIP 包含模板與模板組件

    Example: 匯出的 ZIP 包含區塊模板檔案
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下區塊模板：
        | slug       | title     | status  |
        | index      | Index     | PUBLISH |
        | single     | Single    | PUBLISH |
      When 用戶 "Admin" 匯出區塊模板
      Then 操作成功
      And 匯出的 ZIP 應包含模板目錄

    Example: 匯出的 ZIP 包含模板組件檔案
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | slug   | title  | area   | status  |
        | header | Header | header | PUBLISH |
        | footer | Footer | footer | PUBLISH |
      When 用戶 "Admin" 匯出區塊模板
      Then 操作成功
      And 匯出的 ZIP 應包含模板組件目錄

  # ==========================================================
  # 匯出失敗
  # ==========================================================

  Rule: 前置（伺服器錯誤）- 匯出生成失敗時回傳伺服器錯誤

    Example: 匯出過程發生伺服器錯誤
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 匯出 ZIP 生成過程發生錯誤
      When 用戶 "Admin" 匯出區塊模板
      Then 操作失敗
      And 錯誤訊息應為 "export generation failed"

  # ==========================================================
  # 無分頁與無 context 參數
  # ==========================================================

  Rule: 後置（特殊端點）- 此端點不支援分頁與 context 參數

    Example: 匯出端點直接回傳完整 ZIP 無需分頁
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 匯出區塊模板
      Then 操作成功
      And 回應不包含分頁標頭
