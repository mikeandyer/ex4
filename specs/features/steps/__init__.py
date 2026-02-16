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
from .aggregate_given import container_running_status  # System-Actor (InstallWordPress 子系統)
from .aggregate_given import container_health_check_status  # System-Actor (InstallWordPress 子系統)
from .aggregate_given import cloudflare_api_status  # System-Actor (ConfigureDNS 子系統)
from .aggregate_given import cloudflare_tunnel_status  # System-Actor (ConfigureDNS 子系統)
from .aggregate_given import cloudflare_dns_zone_records  # System-Actor (ConfigureDNS 子系統)
from .aggregate_given import dns_record_info  # System-Actor (ConfigureDNS 子系統)
from .aggregate_given import nginx_status  # System-Actor (ConfigureDNS 子系統)
from .aggregate_given import nginx_existing_routes  # System-Actor (ConfigureDNS 子系統)
from .aggregate_given import route_info  # System-Actor (ConfigureDNS 子系統)
from .aggregate_given import wordpress_url_response_status  # System-Actor (ConfigureDNS 子系統)
from .aggregate_given import wordpress_url_no_wp_marker  # System-Actor (ConfigureDNS 子系統)
from .aggregate_given import authenticate_user_zh  # Billing (中文認證)
from .aggregate_given import user_no_stripe_customer  # Billing
from .aggregate_given import user_stripe_customer_id  # Billing
from .aggregate_given import user_trial_status  # Billing
from .aggregate_given import user_plan_given  # Billing
from .aggregate_given import user_active_subscription  # Billing
from .aggregate_given import user_no_subscription  # Billing
from .aggregate_given import user_single_subscription  # Billing
from .aggregate_given import subscription_exists  # Billing
from .aggregate_given import stripe_checkout_session_metadata  # Billing (Stripe)
from .aggregate_given import stripe_active_prices  # Billing (Stripe)
from .aggregate_given import stripe_no_active_prices  # Billing (Stripe)
from .aggregate_given import stripe_customer_invoices  # Billing (Stripe)
from .aggregate_given import stripe_customer_invoices_count  # Billing (Stripe)
from .aggregate_given import stripe_customer_payment_methods  # Billing (Stripe)
from .aggregate_given import stripe_no_payment_methods  # Billing (Stripe)
from .aggregate_given import domain_registered  # Domains
from .aggregate_given import domain_deleted  # Domains
from .aggregate_given import domain_dns_verified  # Domains
from .aggregate_given import domain_dns_propagation  # Domains
from .aggregate_given import user_paid_websites_count  # Domains
from .aggregate_given import user_verified_domains_count  # Domains
from .aggregate_given import user_creates_website_zh  # Domains (中文版)
from .aggregate_given import deployment_completed_event_zh  # Domains (中文版)
from .aggregate_given import domain_linked_to_website  # Domains
from .aggregate_given import domain_nameservers_provider  # Domains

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
from .commands import unauthenticated_create_checkout_session  # Billing
from .commands import create_checkout_session  # Billing
from .commands import create_checkout_session_with_details  # Billing
from .commands import unauthenticated_create_portal_session  # Billing
from .commands import create_portal_session  # Billing
from .commands import stripe_webhook_invalid_signature  # Billing (Stripe)
from .commands import stripe_webhook_unsupported  # Billing (Stripe)
from .commands import stripe_webhook_checkout_completed  # Billing (Stripe)
from .commands import stripe_webhook_subscription_updated  # Billing (Stripe)
from .commands import stripe_webhook_subscription_deleted  # Billing (Stripe)
from .commands import unauthenticated_register_domain  # Domains
from .commands import register_domain_no_name  # Domains
from .commands import register_domain  # Domains
from .commands import unauthenticated_verify_dns  # Domains
from .commands import verify_dns  # Domains
from .commands import verify_dns_no_id  # Domains
from .commands import unauthenticated_link_domain  # Domains
from .commands import link_domain  # Domains (@given + @when)
from .commands import link_domain_with_details  # Domains
from .commands import unauthenticated_unlink_domain  # Domains
from .commands import unlink_domain  # Domains (@given + @when)
from .commands import unlink_domain_no_id  # Domains
from .commands import unauthenticated_relink_domain  # Domains
from .commands import relink_domain  # Domains (@given + @when)
from .commands import relink_domain_with_details  # Domains
from .commands import unauthenticated_delete_domain  # Domains
from .commands import delete_domain  # Domains
from .commands import delete_domain_no_id  # Domains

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
from .aggregate_then import user_has_stripe_customer_id  # Billing
from .aggregate_then import no_state_changes  # Billing
from .aggregate_then import subscription_exists_with  # Billing
from .aggregate_then import website_subscription_status  # Billing
from .aggregate_then import user_plan_should_be  # Billing
from .aggregate_then import subscription_status_should_be  # Billing
from .aggregate_then import domain_exists_for_user  # Domains
from .aggregate_then import domain_status_should_be  # Domains
from .aggregate_then import register_result_dns_instructions  # Domains
from .aggregate_then import domain_has_cloudflare_hostname  # Domains
from .aggregate_then import domain_linked_to_website_then  # Domains
from .aggregate_then import website_linked_domain  # Domains
from .aggregate_then import domain_not_linked  # Domains
from .aggregate_then import website_linked_domain_empty  # Domains
from .aggregate_then import domain_not_exists_for_user  # Domains
from .aggregate_then import domain_cloudflare_hostname_cleared  # Domains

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
from .query import query_pricing_plans  # Billing
from .query import unauthenticated_query_subscription  # Billing
from .query import query_subscription  # Billing
from .query import unauthenticated_query_invoices  # Billing
from .query import query_invoices  # Billing
from .query import query_invoices_with_limit  # Billing
from .query import unauthenticated_check_can_create_website  # Billing
from .query import check_can_create_website  # Billing
from .query import unauthenticated_query_payment_methods  # Billing
from .query import query_payment_methods  # Billing
from .query import unauthenticated_list_domains  # Domains
from .query import list_domains  # Domains
from .query import unauthenticated_get_domain  # Domains
from .query import get_domain  # Domains
from .query import get_domain_by_id  # Domains
from .query import get_domain_no_id  # Domains
from .query import unauthenticated_get_domain_quota  # Domains
from .query import get_domain_quota  # Domains
from .query import unauthenticated_detect_dns_provider  # Domains
from .query import detect_dns_provider_no_domain  # Domains
from .query import detect_dns_provider  # Domains
from .query import unauthenticated_check_dns_propagation  # Domains
from .query import check_dns_propagation  # Domains
from .query import check_dns_propagation_no_id  # Domains
from .query import unauthenticated_get_link_progress  # Domains (SSE)
from .query import get_link_progress  # Domains (SSE)
from .query import get_link_progress_no_id  # Domains (SSE)
from .query import unauthenticated_get_unlink_progress  # Domains (SSE)
from .query import get_unlink_progress  # Domains (SSE)
from .query import get_unlink_progress_no_id  # Domains (SSE)
from .query import unauthenticated_get_relink_progress  # Domains (SSE)
from .query import get_relink_progress  # Domains (SSE)
from .query import get_relink_progress_no_id  # Domains (SSE)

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
from .system_commands import create_dns_record  # System-Actor (ConfigureDNS 子系統)
from .system_commands import register_subdomain_route  # System-Actor (ConfigureDNS 子系統)
from .system_commands import verify_dns_access  # System-Actor (ConfigureDNS 子系統)

# ReadModel Then
from .readmodel_then import query_result_contains
from .readmodel_then import each_log_entry_contains
from .readmodel_then import query_result_empty
from .readmodel_then import response_should_contain  # System-Actor (驗證父層 API 回傳)
from .readmodel_then import log_should_contain  # System-Actor (驗證部署日誌)
from .readmodel_then import response_contains_checkout_url  # Billing
from .readmodel_then import response_contains_portal_url  # Billing
from .readmodel_then import query_result_null  # Billing
from .readmodel_then import query_result_invoice_count  # Billing
from .readmodel_then import query_result_contains_zh  # Billing (中文版)
from .readmodel_then import query_result_empty_zh  # Billing (中文版)
from .readmodel_then import domain_dns_instructions  # Domains
from .readmodel_then import sse_progress_events  # Domains (SSE)

# Orchestrator Commands (Bridge)
from .orchestrator_commands import deployment_pipeline
from .orchestrator_commands import install_wordpress_pipeline  # InstallWordPress 子管線
from .orchestrator_commands import configure_dns_pipeline  # ConfigureDNS 子管線

# Orchestrator Given (Setup + Bridge + Prerequisite + Global State)
from .orchestrator_given import setup_website
from .orchestrator_given import infrastructure_status as orch_infrastructure_status
from .orchestrator_given import database_status as orch_database_status
from .orchestrator_given import dns_record_conflict
from .orchestrator_given import prerequisite_deployment_step  # Prerequisite Given
from .orchestrator_given import nginx_route_conflict  # Bridge Given (ConfigureDNS)
from .orchestrator_given import dns_access_status  # Bridge Given (ConfigureDNS)
from .orchestrator_given import wordpress_health_status  # Global State Given (InstallWordPress)

# Orchestrator Then (Bridge Aggregate)
from .orchestrator_then import bridge_aggregate_non_null
from .orchestrator_then import bridge_aggregate_exact

# Orchestrator Query (Bridge)
from .orchestrator_query import query_deployment_logs

# Common Then (Orchestrator additions)
from .common_then import failure_with_message
