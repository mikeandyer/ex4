#!/usr/bin/env bash
# =============================================================================
# Batch runner for 00-System-Database-Migration-Analysis.core.md
# =============================================================================
# Usage:
#   ./scripts/run-domain-services-migration-analysis.sh              # List all 399
#   ./scripts/run-domain-services-migration-analysis.sh --manifest  # Output manifest JSON
#   ./scripts/run-domain-services-migration-analysis.sh --sample 5  # Sample 5 paths
# =============================================================================

set -e
SPECS_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DOMAIN_SERVICES_FEATURES=$(find "$SPECS_ROOT/specs/features/api-endpoint" -path "*/domain-services/*" -name "*.feature" | sort)

count() {
  echo "$DOMAIN_SERVICES_FEATURES" | grep -c . || true
}

case "${1:-}" in
  --manifest)
    {
      echo "{"
      echo "  \"total\": $(count),"
      echo "  \"dbml\": \"$SPECS_ROOT/specs/erm.dbml\","
      echo "  \"prisma_schema\": \"$SPECS_ROOT/wpnext/prisma/schema.prisma\","
      echo "  \"prompt\": \"$SPECS_ROOT/prompts/system-actor/e2e-system-actor/00-System-Database-Migration-Analysis.core.md\","
      echo "  \"features\": ["
      first=1
      while IFS= read -r path; do
        [ -z "$path" ] && continue
        rel="${path#$SPECS_ROOT/}"
        [ "$first" -eq 1 ] && first=0 || echo ","
        printf '    "%s"' "$rel"
      done <<< "$DOMAIN_SERVICES_FEATURES"
      echo ""
      echo "  ]"
      echo "}"
    }
    ;;
  --sample)
    n="${2:-5}"
    echo "$DOMAIN_SERVICES_FEATURES" | shuf | head -n "$n"
    ;;
  *)
    echo "Domain-services feature files ($(count) total):"
    echo ""
    echo "$DOMAIN_SERVICES_FEATURES"
    ;;
esac
