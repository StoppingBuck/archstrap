#!/usr/bin/env bash
# 20-aur.sh - Install AUR helper (paru) and AUR packages
#
# This script:
#   1. Installs paru (AUR helper) if not already installed
#   2. Installs AUR packages listed in config/aur.txt
#
# Paru installation strategy:
#   - First tries to install from official repos (if available)
#   - Falls back to building from AUR source if needed
#
# This script is idempotent: safe to run multiple times.

set -euo pipefail

# ==============================================================================
# Setup
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# shellcheck source=scripts/lib.sh
source "$SCRIPT_DIR/lib.sh"

# ==============================================================================
# Paru Installation
# ==============================================================================

install_paru() {
    log_info "Installing paru AUR helper..."
    
    # Check if paru is already available
    if have_cmd paru; then
        log_success "paru is already installed"
        return 0
    fi
    
    # Check if we can install from official repos (sometimes it's available)
    if pacman -Ss '^paru$' &>/dev/null && ! is_pacman_installed paru; then
        log_info "Installing paru from official repositories..."
        sudo pacman -S --needed --noconfirm paru
        log_success "paru installed from official repos"
        return 0
    fi
    
    # Build from AUR source
    log_info "Building paru from AUR source..."
    
    # Ensure base-devel and git are installed (needed for building AUR packages)
    if ! is_pacman_installed base-devel; then
        log_info "Installing base-devel (required for building AUR packages)..."
        sudo pacman -S --needed --noconfirm base-devel
    fi
    
    if ! is_pacman_installed git; then
        log_info "Installing git (required for cloning AUR packages)..."
        sudo pacman -S --needed --noconfirm git
    fi
    
    # Create temporary build directory
    local build_dir
    build_dir=$(mktemp -d)
    trap "rm -rf '$build_dir'" EXIT
    
    # Clone and build paru
    log_info "Cloning paru from AUR..."
    git clone https://aur.archlinux.org/paru.git "$build_dir/paru"
    
    cd "$build_dir/paru"
    log_info "Building paru package..."
    makepkg -si --needed --noconfirm
    
    cd "$REPO_ROOT"
    
    # Verify installation
    if have_cmd paru; then
        log_success "paru successfully installed from AUR"
    else
        log_error "Failed to install paru"
        return 1
    fi
}

# ==============================================================================
# Main
# ==============================================================================

log_info "Setting up AUR packages..."
echo

# Install paru if needed
install_paru
echo

# Install AUR packages from config/aur.txt
AUR_PACKAGE_LIST="$REPO_ROOT/config/aur.txt"

if [[ -f "$AUR_PACKAGE_LIST" ]]; then
    install_aur_packages "$AUR_PACKAGE_LIST"
else
    log_warn "AUR package list not found: $AUR_PACKAGE_LIST (skipping)"
fi

echo
log_success "AUR setup complete"
