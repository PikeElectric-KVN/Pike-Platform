#!/usr/bin/env bash
# pike-platform :: ai-dev-factory/orchestrator/bicep-impact.sh
#
# Moved to ci/units/bicep-impact.sh (ADR-0007 Phase 1) so CI and the AI
# Development Factory share one implementation. This wrapper keeps the old
# path working for existing callers (.sandcastle prompts, docs, muscle memory).
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/ci/units/bicep-impact.sh" "$@"
