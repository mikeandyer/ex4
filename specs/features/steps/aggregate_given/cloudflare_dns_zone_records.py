# specs/features/steps/aggregate_given/cloudflare_dns_zone_records.py

from behave import given


@given('Cloudflare DNS zone 中已有以下記錄：')
def step_impl(context):

    for row in context.table:
        subdomain = row["subdomain"]
        context.external.dns.add_existing_record(subdomain)
