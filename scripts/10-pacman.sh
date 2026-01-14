#!/usr/bin/env bash
# 10-pacman.sh - Install packages from official Arch repositories
#
# This script reads package lists from config/packages/*.txt and installs
# them using pacman. It's idempotent: already-installed packages are skipped.
#
# Package lists processed (in order):
#   - config/packages/base.txt    : Core system utilities
#   - config/packages/desktop.txt : Desktop environment and GUI apps
#   - config/packages/dev.txt     : Development tools
#   - config/packages/gaming.txt  : Gaming-related packages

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

log_info "Installing packages from official repositories..."
echo

# Sync package databases first (safe, doesn't upgrade packages)
log_info "Synchronizing package databases..."
sudo pacman -Sy

echo

# Define package lists to process (in order)
PACKAGE_LISTS=(
    "$REPO_ROOT/config/packages/base.txt"
    "$REPO_ROOT/config/packages/desktop.txt"
    "$REPO_ROOT/config/packages/dev.txt"
    "$REPO_ROOT/config/packages/gaming.txt"
)

# Process each package list
for pkg_list in "${PACKAGE_LISTS[@]}"; do
    if [[ -f "$pkg_list" ]]; then
        install_pacman_packages "$pkg_list"
        echo
    else
        log_info "Package list not found: $pkg_list (skipping)"
        echo
    fi
done

log_success "Pacman package installation complete"
