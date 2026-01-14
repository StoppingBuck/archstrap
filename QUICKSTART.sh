#!/usr/bin/env bash
# QUICKSTART.sh - Test the bootstrap system structure
#
# This script performs a dry-run check to verify the bootstrap
# system is properly configured. It doesn't install anything.
#
# Run this before running the actual bootstrap to catch any
# configuration issues early.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  Archstrap Bootstrap System - Pre-flight Check                ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo

# Check structure
echo "📁 Checking repository structure..."

required_files=(
    "bootstrap.sh"
    "scripts/lib.sh"
    "scripts/10-pacman.sh"
    "scripts/20-aur.sh"
    "scripts/30-services.sh"
    "scripts/40-chezmoi.sh"
    "config/packages/base.txt"
    "config/packages/desktop.txt"
    "config/packages/dev.txt"
    "config/packages/gaming.txt"
    "config/aur.txt"
    "config/services.txt"
)

missing_files=()
for file in "${required_files[@]}"; do
    if [[ -f "$REPO_ROOT/$file" ]]; then
        echo "  ✓ $file"
    else
        echo "  ✗ MISSING: $file"
        missing_files+=("$file")
    fi
done

if [[ ${#missing_files[@]} -gt 0 ]]; then
    echo
    echo "❌ ERROR: Missing ${#missing_files[@]} required file(s)"
    exit 1
fi

echo
echo "✅ All required files present"
echo

# Check executability
echo "🔧 Checking script permissions..."

scripts=(
    "bootstrap.sh"
    "scripts/10-pacman.sh"
    "scripts/20-aur.sh"
    "scripts/30-services.sh"
    "scripts/40-chezmoi.sh"
    "scripts/lib.sh"
)

non_executable=()
for script in "${scripts[@]}"; do
    if [[ -x "$REPO_ROOT/$script" ]]; then
        echo "  ✓ $script (executable)"
    else
        echo "  ✗ $script (NOT executable)"
        non_executable+=("$script")
    fi
done

if [[ ${#non_executable[@]} -gt 0 ]]; then
    echo
    echo "⚠️  WARNING: ${#non_executable[@]} script(s) not executable"
    echo "   Run: chmod +x ${non_executable[*]}"
    echo
fi

echo
echo "✅ Permission check complete"
echo

# Check syntax
echo "📝 Checking bash syntax..."

syntax_errors=()
for script in "${scripts[@]}"; do
    if bash -n "$REPO_ROOT/$script" 2>/dev/null; then
        echo "  ✓ $script (valid syntax)"
    else
        echo "  ✗ $script (SYNTAX ERROR)"
        syntax_errors+=("$script")
    fi
done

if [[ ${#syntax_errors[@]} -gt 0 ]]; then
    echo
    echo "❌ ERROR: ${#syntax_errors[@]} script(s) with syntax errors"
    exit 1
fi

echo
echo "✅ All scripts have valid syntax"
echo

# Check config files
echo "📋 Checking configuration files..."

config_files=(
    "config/packages/base.txt"
    "config/packages/desktop.txt"
    "config/packages/dev.txt"
    "config/packages/gaming.txt"
    "config/aur.txt"
    "config/services.txt"
)

empty_files=()
for config in "${config_files[@]}"; do
    # Count non-empty, non-comment lines
    count=$(grep -v '^[[:space:]]*#' "$REPO_ROOT/$config" 2>/dev/null | grep -v '^[[:space:]]*$' | wc -l || true)
    if [[ $count -gt 0 ]]; then
        echo "  ✓ $config ($count packages/services)"
    else
        echo "  ℹ️  $config (empty)"
        empty_files+=("$config")
    fi
done

if [[ ${#empty_files[@]} -gt 0 ]]; then
    echo
    echo "ℹ️  INFO: ${#empty_files[@]} config file(s) are empty"
    echo "   This is OK, but those steps will be skipped during bootstrap"
fi

echo
echo "✅ Configuration files validated"
echo

# Summary
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  Pre-flight Check Complete                                    ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo

if [[ ${#missing_files[@]} -eq 0 ]] && [[ ${#syntax_errors[@]} -eq 0 ]]; then
    echo "✅ System is ready to bootstrap!"
    echo
    echo "Next steps:"
    echo "  1. Customize config files in config/"
    echo "  2. Add your dotfiles to chezmoi/"
    echo "  3. Run: ./bootstrap.sh"
    echo
    exit 0
else
    echo "❌ System has issues that need to be fixed first"
    echo
    exit 1
fi
