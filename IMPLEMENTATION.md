# Implementation Summary

This document provides a technical overview of the archstrap bootstrap system implementation.

## Architecture

The system follows a modular, pipeline-based architecture:

```
bootstrap.sh (orchestrator)
    ↓
scripts/lib.sh (shared utilities)
    ↓
┌───────────────────────────────────────────┐
│  10-pacman.sh  → 20-aur.sh  → 30-services.sh  → 40-chezmoi.sh  │
└───────────────────────────────────────────┘
         ↓              ↓              ↓              ↓
    config/        config/        config/        chezmoi/
    packages/      aur.txt        services.txt
```

## Key Design Decisions

### 1. Idempotency
Every operation checks current state before taking action:
- `is_pacman_installed()` before installing packages
- `is_service_enabled()` before enabling services
- `have_cmd chezmoi` before installing
- Chezmoi's `apply` is naturally idempotent

### 2. Error Handling
- All scripts use `set -euo pipefail` for fail-fast behavior
- Helper functions return proper exit codes
- Network connectivity checked early in bootstrap
- Clear error messages with color coding

### 3. Data/Logic Separation
- **Data**: config/*.txt files (declarative package/service lists)
- **Logic**: scripts/*.sh (bash implementations)
- Benefits: Easy customization, no need to edit scripts

### 4. Security
- Never run as root (use sudo only when needed)
- No interactive prompts (use --noconfirm flags)
- Files never overwritten directly (chezmoi manages dotfiles)
- Package verification via pacman/paru

## File-by-File Breakdown

### bootstrap.sh
**Purpose**: Main orchestrator  
**Key Functions**:
- Sources lib.sh for shared utilities
- Runs preflight checks (commands, network, not-root)
- Executes numbered scripts in sequence
- Provides user-friendly output

**Design**: Simple, readable, heavily commented. Treats numbered scripts as independent modules.

### scripts/lib.sh
**Purpose**: Shared helper library  
**Key Functions**:
```bash
# Logging
log_info(), log_warn(), log_error(), log_success()

# Utilities
have_cmd(), require_cmd(), run()

# Package Management
is_pacman_installed(), install_pacman_packages()
is_aur_installed(), install_aur_packages()
read_package_list()

# Services
is_service_enabled(), enable_service()

# Network
check_network()
```

**Design**: Pure functions, no side effects. Color-coded output for better UX.

### scripts/10-pacman.sh
**Purpose**: Install packages from official repos  
**Strategy**:
1. Sync package databases (`pacman -Sy`)
2. Read package lists (base, desktop, dev, gaming)
3. Check which packages are already installed
4. Install only missing packages with `--needed --noconfirm`

**Idempotent**: ✅ Skips already-installed packages

### scripts/20-aur.sh
**Purpose**: Set up AUR and install AUR packages  
**Strategy**:
1. Check if paru exists
2. If not, try installing from official repos
3. If still missing, build from AUR source (git clone + makepkg)
4. Install AUR packages from config/aur.txt using paru

**Idempotent**: ✅ Checks for paru before building, skips installed AUR packages

**Dependencies**: Ensures base-devel and git are installed before building

### scripts/30-services.sh
**Purpose**: Enable systemd services  
**Strategy**:
1. Read services from config/services.txt
2. Check if each service is already enabled
3. Enable and start services that aren't enabled yet

**Idempotent**: ✅ Uses `systemctl is-enabled` check

### scripts/40-chezmoi.sh
**Purpose**: Install and apply dotfiles  
**Strategy**:
1. Install chezmoi if missing
2. Check if chezmoi is already initialized (~/.local/share/chezmoi exists)
3. If first run: `chezmoi init --apply --source <repo>/chezmoi`
4. If subsequent run: `chezmoi apply`

**Idempotent**: ✅ Chezmoi only applies changed files

**Design**: Uses local repo's chezmoi/ directory as source, avoiding second clone

## Configuration File Format

All config files follow the same simple format:

```
# Comments start with #
package-name-1
package-name-2  # inline comments supported

# Blank lines are ignored

package-name-3
```

**Processing**:
```bash
read_package_list() {
    grep -v '^[[:space:]]*#' "$file" |    # Remove comment lines
    grep -v '^[[:space:]]*$' |            # Remove blank lines
    sed 's/[[:space:]]*#.*//' |           # Remove inline comments
    sed 's/^[[:space:]]*//;s/[[:space:]]*$//'  # Trim whitespace
}
```

## Logging System

Color-coded output for better visibility:
- 🔵 **INFO** (Cyan): Normal operations
- 🟡 **WARN** (Yellow): Skipped items, non-critical issues
- 🔴 **ERROR** (Red): Failures
- 🟢 **SUCCESS** (Green): Completions

All logs go to stderr, allowing stdout redirection if needed.

## Testing Idempotency

To verify idempotency:
```bash
./bootstrap.sh        # First run: installs everything
./bootstrap.sh        # Second run: should show "already installed" for all items
```

Expected output on second run:
- "✓ package-name (already installed)" for all packages
- "✓ service-name (already enabled)" for all services
- No actual package installations or service enables

## Extending the System

### Adding a New Script
1. Create `scripts/50-yourscript.sh`
2. Add shebang and `set -euo pipefail`
3. Source `lib.sh`
4. Implement idempotent logic
5. Make executable: `chmod +x scripts/50-yourscript.sh`
6. Add to bootstrap.sh execution sequence

### Adding a New Package Category
1. Create `config/packages/your-category.txt`
2. Add package names (one per line)
3. Update `scripts/10-pacman.sh` to include it in `PACKAGE_LISTS` array

### Adding New Helper Functions
1. Edit `scripts/lib.sh`
2. Follow existing patterns (pure functions, clear names)
3. Add comments explaining purpose and usage

## Common Pitfalls Avoided

1. **Partial upgrades**: We use `pacman -Sy` (sync databases) + `--needed` flag, not `-Syu`, to avoid forcing full system upgrade
2. **Running as root**: Explicit check prevents accidental root execution
3. **Network failures**: Early network check prevents cryptic errors later
4. **Non-idempotent operations**: Every operation checks current state first
5. **Interactive prompts**: Use `--noconfirm` flags throughout
6. **Hardcoded paths**: Use `$SCRIPT_DIR` and `$REPO_ROOT` variables

## Performance Considerations

- **Package installation**: Batched by category to minimize sudo/pacman invocations
- **Service checks**: Fast `systemctl is-enabled` checks before slower enable operations
- **File parsing**: Efficient grep/sed pipelines, no loops where possible
- **Network**: Single ping check at start, not per-package

## Future Enhancements (Not Implemented)

Potential additions for future versions:
- Optional encryption of chezmoi source
- Support for multiple desktop environments (detection + conditional packages)
- Parallel package installation where safe
- Rollback mechanism (snapshot before changes)
- Post-install hooks for custom scripts
- Automatic pacman.conf tweaks (parallel downloads, etc.)

## Maintenance

To keep this system working:
1. **Test on fresh Arch install** periodically
2. **Update package names** if upstream renames packages
3. **Check AUR build** still works for paru
4. **Verify chezmoi** commands remain compatible

## License & Attribution

This is open-source, use freely. Inspired by:
- Arch Wiki best practices
- Nix/Home Manager's declarative approach
- Infrastructure-as-Code principles
- Personal pain from manually reinstalling Arch too many times
