# archstrap - Arch Linux Bootstrap System

> Be me  
> It's that time again  
> Boot Arch from flash drive  
> Follow ArchWiki to make sure you mount your drives correctly as well as network, sudo and git  
> Nuke Windows  
> Clone this repo  
> Run the bootstrap.sh  
> Reboot  
> Now you are in your desktop environment with all your apps present and configured just the way you like them

## What is this?

**archstrap** is a declarative, idempotent bootstrap system for Arch Linux. It automates the tedious parts of setting up a fresh Arch installation: installing packages, enabling services, and applying your dotfiles.

The key features:
- ✅ **Idempotent**: Run it multiple times safely. It only changes what needs changing.
- ✅ **Declarative**: Package lists live in simple text files, not scattered in scripts.
- ✅ **Comprehensive**: Handles pacman packages, AUR packages, systemd services, and dotfiles.
- ✅ **Portable**: Pure bash. No Python, no external dependencies beyond a minimal Arch install.
- ✅ **Clear logging**: Color-coded output shows what's happening and what was skipped.

## Prerequisites

Before running this bootstrap:

1. **Complete a minimal Arch installation** following the [ArchWiki Installation Guide](https://wiki.archlinux.org/title/Installation_guide):
   - Partition and mount your drives
   - Install base system (`pacstrap`)
   - Configure bootloader
   - Set up network connectivity
   - Create your user and configure sudo
   - Install git: `sudo pacman -S git`

2. **Boot into your fresh Arch system** with working network and sudo.

3. **Clone this repo**:
   ```bash
   git clone https://github.com/yourusername/archstrap.git
   cd archstrap
   ```

## How to Use

First, verify the bootstrap system is properly configured:

```bash
./QUICKSTART.sh
```

This performs a dry-run check without installing anything. It validates:
- All required files are present
- Scripts have correct permissions and syntax
- Configuration files are readable

Then run the actual bootstrap:

```bash
./bootstrap.sh
```

The script will:
1. Install packages from official repos (config/packages/*.txt)
2. Set up paru (AUR helper) and install AUR packages (config/aur.txt)
3. Enable systemd services (config/services.txt)
4. Apply your dotfiles via chezmoi (from chezmoi/ directory)

After completion, **reboot** and enjoy your fully configured system.

## Project Structure

```
archstrap/
├── bootstrap.sh              # Main entry point - run this!
├── scripts/
│   ├── lib.sh               # Shared helper functions
│   ├── 10-pacman.sh         # Install pacman packages
│   ├── 20-aur.sh            # Install AUR helper + AUR packages
│   ├── 30-services.sh       # Enable systemd services
│   └── 40-chezmoi.sh        # Apply dotfiles with chezmoi
├── config/
│   ├── packages/
│   │   ├── base.txt         # Core system packages
│   │   ├── desktop.txt      # Desktop environment & GUI apps
│   │   ├── dev.txt          # Development tools
│   │   └── gaming.txt       # Gaming packages
│   ├── aur.txt              # AUR packages
│   └── services.txt         # Systemd services to enable
└── chezmoi/                 # Dotfiles managed by chezmoi
    ├── dot_zshrc.tmpl
    └── dot_config/
        ├── hypr/
        ├── nvim/
        └── retroarch/
```

## Configuration Files

### Package Lists (config/packages/*.txt)

Each file contains one package name per line. Comments (lines starting with `#`) and blank lines are ignored.

Example `config/packages/base.txt`:
```
# Core utilities
git
vim
htop
wget
curl
```

Supported package list files:
- `base.txt`: Essential utilities
- `desktop.txt`: DE/WM, fonts, GUI apps
- `dev.txt`: Compilers, editors, version control
- `gaming.txt`: Steam, Wine, etc.

### AUR Packages (config/aur.txt)

Same format as package lists. Requires `paru` (installed automatically).

Example:
```
# AUR packages
brave-bin
vscodium-bin
```

### Services (config/services.txt)

List systemd services to enable (one per line).

Example:
```
# Enable services
NetworkManager
bluetooth
sshd
```

### Dotfiles (chezmoi/)

The `chezmoi/` directory contains your dotfiles managed by [chezmoi](https://www.chezmoi.io/).

Files are named with chezmoi's conventions:
- `dot_zshrc.tmpl` → `~/.zshrc`
- `dot_config/nvim/` → `~/.config/nvim/`

The bootstrap automatically:
1. Installs chezmoi
2. Initializes chezmoi with this repo's `chezmoi/` as the source
3. Applies all dotfiles to `$HOME`

To manage dotfiles after bootstrap:
```bash
chezmoi edit ~/.zshrc     # Edit a dotfile
chezmoi apply             # Apply changes
chezmoi diff              # Preview what would change
```

## Principles

**Separation of Data and Logic**
- Package names live in `config/` text files
- Logic lives in `scripts/`
- This makes it easy to customize without touching bash code

**Idempotency**
- Every script checks "is this already done?" before acting
- Safe to run `./bootstrap.sh` multiple times
- Only missing packages/services get installed/enabled

**No Root Access**
- Run as your regular user
- Scripts use `sudo` only when necessary
- Never run `./bootstrap.sh` as root!

**chezmoi Owns Everything in $HOME**
- All dotfiles are managed through chezmoi
- Scripts never directly overwrite files in `$HOME`
- This prevents conflicts and makes dotfile management consistent

## Customization

1. **Fork this repo** to your own GitHub account
2. **Edit package lists** in `config/`
3. **Add your dotfiles** to `chezmoi/`
4. **Commit and push** your changes
5. **Clone your fork** on a fresh Arch install
6. **Run `./bootstrap.sh`**

## Advanced Usage

### Running Individual Scripts

Each script can be run independently (they're idempotent):

```bash
./scripts/10-pacman.sh     # Just install pacman packages
./scripts/20-aur.sh        # Just set up AUR
./scripts/30-services.sh   # Just enable services
./scripts/40-chezmoi.sh    # Just apply dotfiles
```

### Debugging

All scripts use `set -euo pipefail` for safety. If something fails:
- Check the colored output for error messages
- Verify network connectivity: `ping archlinux.org`
- Ensure sudo is configured: `sudo -v`
- Check package names are spelled correctly in config files

### Re-running After Changes

Made changes to your config files? Just run again:
```bash
./bootstrap.sh
```

Only new/missing items will be installed. Already-installed packages are skipped.

## FAQ

**Q: Do I need to run this as root?**  
A: No! Run as your regular user. The scripts use `sudo` when needed.

**Q: What if I don't want some category of packages?**  
A: Just leave that `.txt` file empty or delete it. The scripts skip missing/empty files.

**Q: Can I use this on an existing Arch installation?**  
A: Yes! It's idempotent. It won't break existing packages/configs.

**Q: How do I update my dotfiles after bootstrap?**  
A: Use chezmoi commands:
```bash
chezmoi edit ~/.zshrc
chezmoi apply
cd ~/.local/share/chezmoi && git commit -am "Update zshrc" && git push
```

**Q: What if a package installation fails?**  
A: Fix the issue (typo in package name? network down?) and re-run. The script will skip already-installed packages.

## License

MIT or whatever. This is a personal bootstrap system. Use it, fork it, modify it however you want.

## Credits

Inspired by the Arch Way: simplicity, correctness, and user-centrality. Built for lazy sysadmins who reinstall Arch more often than they should.
