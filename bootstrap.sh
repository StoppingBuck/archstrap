#!/usr/bin/env bash
# bootstrap.sh - Main entry point for Arch Linux bootstrap system
#
# This script orchestrates the entire bootstrap process by calling
# numbered scripts in sequence. Each script is idempotent and can
# be run multiple times safely.
#
# Usage: ./bootstrap.sh
#
# Prerequisites:
# - Minimal Arch Linux installation with working network
# - sudo configured for your user
# - git installed (to clone this repo)

set -euo pipefail

# ==============================================================================
# Setup
# ==============================================================================

# Get the directory where this script lives
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Source helper library
# shellcheck source=scripts/lib.sh
source "$SCRIPT_DIR/scripts/lib.sh"

# ==============================================================================
# Preflight Checks
# ==============================================================================

log_info "==================================================================="
log_info "  Arch Linux Bootstrap System (archstrap)"
log_info "==================================================================="
echo

# Verify required commands exist
require_cmd pacman
require_cmd sudo
require_cmd systemctl

# Check network connectivity
check_network
echo

# Verify we're not running as root
if [[ $EUID -eq 0 ]]; then
    log_error "This script should NOT be run as root."
    log_error "Run it as your regular user. Sudo will be used when needed."
    exit 1
fi

# ==============================================================================
# Execute Bootstrap Scripts
# ==============================================================================

log_info "Starting bootstrap process..."
echo

# 10-pacman.sh: Install packages from official repositories
if [[ -x "$SCRIPT_DIR/scripts/10-pacman.sh" ]]; then
    log_info "--- Step 1: Installing pacman packages ---"
    bash "$SCRIPT_DIR/scripts/10-pacman.sh"
    echo
else
    log_warn "scripts/10-pacman.sh not found or not executable (skipping)"
fi

# 20-aur.sh: Install AUR helper and AUR packages
if [[ -x "$SCRIPT_DIR/scripts/20-aur.sh" ]]; then
    log_info "--- Step 2: Setting up AUR and AUR packages ---"
    bash "$SCRIPT_DIR/scripts/20-aur.sh"
    echo
else
    log_warn "scripts/20-aur.sh not found or not executable (skipping)"
fi

# 30-services.sh: Enable systemd services
if [[ -x "$SCRIPT_DIR/scripts/30-services.sh" ]]; then
    log_info "--- Step 3: Enabling systemd services ---"
    bash "$SCRIPT_DIR/scripts/30-services.sh"
    echo
else
    log_warn "scripts/30-services.sh not found or not executable (skipping)"
fi

# 40-chezmoi.sh: Apply dotfiles via chezmoi
if [[ -x "$SCRIPT_DIR/scripts/40-chezmoi.sh" ]]; then
    log_info "--- Step 4: Applying dotfiles with chezmoi ---"
    bash "$SCRIPT_DIR/scripts/40-chezmoi.sh"
    echo
else
    log_warn "scripts/40-chezmoi.sh not found or not executable (skipping)"
fi

# ==============================================================================
# Completion
# ==============================================================================

echo
log_success "==================================================================="
log_success "  Bootstrap complete!"
log_success "==================================================================="
echo
log_info "Next steps:"
log_info "  1. Review any warnings or errors above"
log_info "  2. Reboot your system to ensure all changes take effect"
log_info "  3. Log in and verify your desktop environment"
echo
log_info "To re-run bootstrap safely (it's idempotent):"
log_info "  cd $SCRIPT_DIR && ./bootstrap.sh"
echo
