#!/usr/bin/env bash
# lib.sh - Shared helper functions for archstrap bootstrap scripts

set -euo pipefail

# Color codes for logging
readonly COLOR_RESET='\033[0m'
readonly COLOR_INFO='\033[0;36m'    # Cyan
readonly COLOR_WARN='\033[0;33m'    # Yellow
readonly COLOR_ERROR='\033[0;31m'   # Red
readonly COLOR_SUCCESS='\033[0;32m' # Green

# ==============================================================================
# Logging Functions
# ==============================================================================

# Log informational message
log_info() {
    echo -e "${COLOR_INFO}[INFO]${COLOR_RESET} $*" >&2
}

# Log warning message
log_warn() {
    echo -e "${COLOR_WARN}[WARN]${COLOR_RESET} $*" >&2
}

# Log error message
log_error() {
    echo -e "${COLOR_ERROR}[ERROR]${COLOR_RESET} $*" >&2
}

# Log success message
log_success() {
    echo -e "${COLOR_SUCCESS}[SUCCESS]${COLOR_RESET} $*" >&2
}

# ==============================================================================
# Utility Functions
# ==============================================================================

# Check if a command exists in PATH
# Usage: have_cmd <command>
# Returns: 0 if command exists, 1 otherwise
have_cmd() {
    command -v "$1" &>/dev/null
}

# Require that a command exists, exit with error if not found
# Usage: require_cmd <command>
require_cmd() {
    if ! have_cmd "$1"; then
        log_error "Required command '$1' not found in PATH"
        exit 1
    fi
}

# Print and execute a command
# Usage: run <command> [args...]
run() {
    log_info "Running: $*"
    "$@"
}

# ==============================================================================
# Package Management Functions
# ==============================================================================

# Check if a package is installed via pacman
# Usage: is_pacman_installed <package>
# Returns: 0 if installed, 1 otherwise
is_pacman_installed() {
    pacman -Qi "$1" &>/dev/null
}

# Read package list from file, filtering comments and blank lines
# Usage: read_package_list <file>
# Outputs: package names, one per line
read_package_list() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        return
    fi
    # Remove comments, trim whitespace, skip empty lines
    grep -v '^[[:space:]]*#' "$file" | grep -v '^[[:space:]]*$' | sed 's/[[:space:]]*#.*//' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}

# Install packages from a package list file using pacman
# Usage: install_pacman_packages <file>
install_pacman_packages() {
    local file="$1"
    
    if [[ ! -f "$file" ]]; then
        log_warn "Package list file not found: $file (skipping)"
        return 0
    fi
    
    local packages
    packages=$(read_package_list "$file")
    
    if [[ -z "$packages" ]]; then
        log_info "No packages found in $file (skipping)"
        return 0
    fi
    
    log_info "Processing package list: $file"
    
    # Collect packages that need installation
    local to_install=()
    while IFS= read -r pkg; do
        if is_pacman_installed "$pkg"; then
            log_info "  ✓ $pkg (already installed)"
        else
            log_info "  → $pkg (will install)"
            to_install+=("$pkg")
        fi
    done <<< "$packages"
    
    # Install missing packages
    if [[ ${#to_install[@]} -gt 0 ]]; then
        log_info "Installing ${#to_install[@]} package(s) via pacman..."
        sudo pacman -S --needed --noconfirm "${to_install[@]}"
        log_success "Installed packages from $file"
    else
        log_info "All packages from $file already installed"
    fi
}

# Check if a package is installed (checks both pacman and AUR)
# Usage: is_aur_installed <package>
# Returns: 0 if installed, 1 otherwise
is_aur_installed() {
    # Same as is_pacman_installed since AUR packages show up in pacman -Qi
    is_pacman_installed "$1"
}

# Install AUR packages using paru
# Usage: install_aur_packages <file>
install_aur_packages() {
    local file="$1"
    
    if [[ ! -f "$file" ]]; then
        log_warn "AUR package list file not found: $file (skipping)"
        return 0
    fi
    
    if ! have_cmd paru; then
        log_error "paru is not installed. Cannot install AUR packages."
        return 1
    fi
    
    local packages
    packages=$(read_package_list "$file")
    
    if [[ -z "$packages" ]]; then
        log_info "No AUR packages found in $file (skipping)"
        return 0
    fi
    
    log_info "Processing AUR package list: $file"
    
    # Collect packages that need installation
    local to_install=()
    while IFS= read -r pkg; do
        if is_aur_installed "$pkg"; then
            log_info "  ✓ $pkg (already installed)"
        else
            log_info "  → $pkg (will install)"
            to_install+=("$pkg")
        fi
    done <<< "$packages"
    
    # Install missing packages
    if [[ ${#to_install[@]} -gt 0 ]]; then
        log_info "Installing ${#to_install[@]} AUR package(s) via paru..."
        paru -S --needed --noconfirm "${to_install[@]}"
        log_success "Installed AUR packages from $file"
    else
        log_info "All AUR packages from $file already installed"
    fi
}

# ==============================================================================
# Service Management Functions
# ==============================================================================

# Check if a systemd service is enabled
# Usage: is_service_enabled <service>
# Returns: 0 if enabled, 1 otherwise
is_service_enabled() {
    systemctl is-enabled "$1" &>/dev/null
}

# Enable and start a systemd service if not already enabled
# Usage: enable_service <service>
enable_service() {
    local service="$1"
    
    if is_service_enabled "$service"; then
        log_info "  ✓ $service (already enabled)"
    else
        log_info "  → Enabling and starting $service..."
        sudo systemctl enable --now "$service"
        log_success "  Enabled $service"
    fi
}

# ==============================================================================
# Network Check
# ==============================================================================

# Check if we have network connectivity
# Usage: check_network
check_network() {
    log_info "Checking network connectivity..."
    if ! ping -c 1 -W 2 archlinux.org &>/dev/null; then
        log_error "No network connectivity. Please configure your network first."
        log_error "See: https://wiki.archlinux.org/title/Network_configuration"
        exit 1
    fi
    log_success "Network connectivity OK"
}
