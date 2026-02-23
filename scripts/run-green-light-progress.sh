#!/bin/bash
# Run domain-services suite and report pass/fail count.
# Usage: ./scripts/run-green-light-progress.sh

cd "$(dirname "$0")/../wpnext" || exit 1
DEPLOYMENT_STRATEGY=noop RED_LIGHT=0 npx cucumber-js --profile domain-services 2>&1 | tee /tmp/green-light-run.log | tail -5
