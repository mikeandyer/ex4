# behave 在載入 step 模組時，globals 可能缺少 __name__，導致相對匯入失敗
if "__name__" not in globals():
    __name__ = "specs.features.steps"
if "__package__" not in globals():
    __package__ = "specs.features.steps"

# Common Then
from .common_then import success
from .common_then import failure
from .common_then import failure_with_reason
from .common_then import error_message
from .common_then import operation_fails
from .common_then import operation_succeeds
from .common_then import error_message_en

# Aggregate Given
from .aggregate_given import authenticate_user
from .aggregate_given import user_free_plan
from .aggregate_given import deployment_completed_event
from .aggregate_given import deployment_started_event
from .aggregate_given import deployment_step_completed_event
from .aggregate_given import event_deployment_failed
from .aggregate_given import website_suspended
from .aggregate_given import website  # System-Actor
from .aggregate_given import deployment_log_given  # System-Actor
from .aggregate_given import infrastructure_status  # System-Actor
from .aggregate_given import wordpress_status  # System-Actor
from .aggregate_given import database_status  # System-Actor
from .aggregate_given import dns_record_given  # System-Actor
from .aggregate_given import mysql_status  # System-Actor (InstallWordPress 子系統)
from .aggregate_given import docker_engine_status  # System-Actor (InstallWordPress 子系統)
from .aggregate_given import database_info  # System-Actor (InstallWordPress 子系統)
from .aggregate_given import container_info  # System-Actor (InstallWordPress 子系統)

# Commands
from .commands import user_has_created_website
from .commands import unauthenticated_create_website
from .commands import create_website_named
from .commands import create_website_without_name
from .commands import create_website_long_name
from .commands import create_website_with_details
from .commands import create_website_long_description
from .commands import user_creates_website
from .commands import unauthenticated_delete_website
from .commands import delete_website
from .commands import delete_website_by_id
from .commands import delete_website_without_id

# Aggregate Then
from .aggregate_then import website_exists
from .aggregate_then import website_status
from .aggregate_then import website_unique_subdomain
from .aggregate_then import website_created_event
from .aggregate_then import website_industry
from .aggregate_then import website_not_exist
from .aggregate_then import hosting_resources_removed
from .aggregate_then import website_permanently_deleted_event
from .aggregate_then import deployment_cancelled
from .aggregate_then import deployment_log  # System-Actor
from .aggregate_then import deployment_progress  # System-Actor
from .aggregate_then import website_field_not_empty  # System-Actor (InstallWordPress 子系統)
from .aggregate_then import website_wp_status  # System-Actor (InstallWordPress 子系統)

# Query
from .query import unauthenticated_query_website_logs
from .query import query_website_logs_by_type
from .query import query_website_logs
from .query import query_logs_without_website_id
from .query import query_website_logs_paginated
from .query import unauthenticated_query_website
from .query import query_website_by_name
from .query import query_website_by_id
from .query import query_website_without_id
from .query import unauthenticated_query_website_list
from .query import query_website_list
from .query import get_website_detail  # System-Actor (查詢父層 API)
from .query import get_website_deployment_logs  # System-Actor (查詢部署日誌)

# System Commands (System-Actor)
from .system_commands import provision_infrastructure
from .system_commands import start_deployment
from .system_commands import install_wordpress
from .system_commands import configure_wordpress
from .system_commands import configure_dns
from .system_commands import handle_deployment_failure
from .system_commands import create_database  # System-Actor (InstallWordPress 子系統)
from .system_commands import deploy_wordpress_container  # System-Actor (InstallWordPress 子系統)
from .system_commands import verify_installation  # System-Actor (InstallWordPress 子系統)

# ReadModel Then
from .readmodel_then import query_result_contains
from .readmodel_then import each_log_entry_contains
from .readmodel_then import query_result_empty
from .readmodel_then import response_should_contain  # System-Actor (驗證父層 API 回傳)
from .readmodel_then import log_should_contain  # System-Actor (驗證部署日誌)

# Orchestrator Commands (Bridge)
from .orchestrator_commands import deployment_pipeline

# Orchestrator Given (Setup + Bridge)
from .orchestrator_given import setup_website
from .orchestrator_given import infrastructure_status as orch_infrastructure_status
from .orchestrator_given import database_status as orch_database_status
from .orchestrator_given import dns_record_conflict

# Orchestrator Query (Bridge)
from .orchestrator_query import query_deployment_logs
