#!/usr/bin/env bash
# 30-services.sh - Enable and start systemd services
#
# This script reads a list of systemd services from config/services.txt
# and enables/starts each one if not already enabled.
#
# Services are enabled with 'systemctl enable --now' which both enables
# them at boot and starts them immediately.
#
# This script is idempotent: already-enabled services are skipped.

set -euo pipefail

# ==============================================================================
# Setup
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# shellcheck source=scripts/lib.sh
source "$SCRIPT_DIR/lib.sh"

# ==============================================================================
# Main
# ==============================================================================

log_info "Enabling systemd services..."
echo

SERVICE_LIST="$REPO_ROOT/config/services.txt"

# Check if service list exists
if [[ ! -f "$SERVICE_LIST" ]]; then
    log_warn "Service list not found: $SERVICE_LIST (skipping)"
    exit 0
fi

# Read services from config file
services=$(read_package_list "$SERVICE_LIST")

if [[ -z "$services" ]]; then
    log_info "No services found in $SERVICE_LIST (skipping)"
    exit 0
fi

log_info "Processing services from $SERVICE_LIST:"
echo

# Enable each service
while IFS= read -r service; do
    enable_service "$service"
done <<< "$services"

echo
log_success "Service configuration complete"
