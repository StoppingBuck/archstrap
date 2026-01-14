#!/usr/bin/env bash
# 40-chezmoi.sh - Install chezmoi and apply dotfiles
#
# This script:
#   1. Installs chezmoi if not already installed
#   2. Initializes chezmoi with the local repo's chezmoi/ directory as source
#   3. Applies dotfiles to $HOME
#
# Strategy:
#   - Uses the repo's chezmoi/ directory as the dotfiles source
#   - On first run: chezmoi init --apply --source <repo>/chezmoi
#   - On subsequent runs: chezmoi apply (idempotent)
#
# This is idempotent: safe to run multiple times.

set -euo pipefail

# ==============================================================================
# Setup
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# shellcheck source=scripts/lib.sh
source "$SCRIPT_DIR/lib.sh"

# ==============================================================================
# Chezmoi Installation
# ==============================================================================

install_chezmoi() {
    log_info "Checking for chezmoi..."
    
    if have_cmd chezmoi; then
        log_success "chezmoi is already installed"
        return 0
    fi
    
    log_info "Installing chezmoi..."
    
    # Try to install from official repos first
    if ! is_pacman_installed chezmoi; then
        sudo pacman -S --needed --noconfirm chezmoi
    fi
    
    # Verify installation
    if have_cmd chezmoi; then
        log_success "chezmoi installed successfully"
    else
        log_error "Failed to install chezmoi"
        return 1
    fi
}

# ==============================================================================
# Dotfiles Application
# ==============================================================================

apply_dotfiles() {
    local chezmoi_source="$REPO_ROOT/chezmoi"
    
    # Verify chezmoi source directory exists
    if [[ ! -d "$chezmoi_source" ]]; then
        log_warn "Chezmoi source directory not found: $chezmoi_source"
        log_warn "Skipping dotfiles application"
        return 0
    fi
    
    log_info "Applying dotfiles from $chezmoi_source..."
    
    # Check if chezmoi is already initialized
    if [[ -d "$HOME/.local/share/chezmoi" ]]; then
        log_info "Chezmoi already initialized. Running 'chezmoi apply'..."
        chezmoi apply --verbose
    else
        log_info "Initializing chezmoi with local source..."
        chezmoi init --apply --source="$chezmoi_source" --verbose
    fi
    
    log_success "Dotfiles applied successfully"
}

# ==============================================================================
# Main
# ==============================================================================

log_info "Setting up dotfiles with chezmoi..."
echo

# Install chezmoi if needed
install_chezmoi
echo

# Apply dotfiles
apply_dotfiles
echo

log_success "Chezmoi setup complete"
log_info ""
log_info "To manage your dotfiles in the future:"
log_info "  chezmoi edit <file>    # Edit a dotfile"
log_info "  chezmoi apply          # Apply changes to \$HOME"
log_info "  chezmoi diff           # See what would change"
log_info ""
log_info "Dotfiles source location: $REPO_ROOT/chezmoi"
