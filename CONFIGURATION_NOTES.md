# Configuration Notes

## Important Information About Your Setup

### Desktop Environment Priority
- **PRIMARY**: KDE Plasma (full-featured, daily driver)
- **SECONDARY**: Hyprland (experimental/learning environment)
- **Display Manager**: SDDM (works with both KDE and Hyprland)

At the SDDM login screen, you'll be able to select which session to boot into.

### Audio Stack
Using **PipeWire** with WirePlumber:
- `pipewire` - Core audio server
- `pipewire-alsa` - ALSA compatibility
- `pipewire-pulse` - PulseAudio compatibility
- `pipewire-jack` - JACK compatibility
- `wireplumber` - Session/policy manager

The services `pipewire` and `pipewire-pulse` are enabled in systemd.

### Controller/Joystick Support
The following packages ensure broad joystick compatibility:
- `linuxconsole` - Joystick utils and configuration
- `js-utils` - Joystick testing utilities
- `sdl2` - SDL2 library (required by most games)
- `libusb` - USB device support
- `ds4drv` - DualShock 4 specific driver
- `input-utils` - Input device utilities
- `evtest` - Event device testing

To test your controllers:
```bash
jstest /dev/input/js0
evtest
```

### RetroArch Configuration
RetroArch is installed with asset packs:
- `retroarch-assets-xmb` - XMB menu assets
- `retroarch-assets-ozone` - Ozone menu assets
- `libretro` - Core library

**Important**: Cores are NOT installed via packages. You mentioned wanting to use RetroArch's built-in core downloader. After installing:

1. Launch RetroArch
2. Go to: Main Menu → Online Updater → Core Downloader
3. Download cores as needed (e.g., PCSX2, Beetle PSX, SNES9x, etc.)

Your chezmoi config will handle the RetroArch configuration that enables the core downloader.

### Emulators
Standalone emulators installed:
- **PCSX2** - PlayStation 2 emulator
- **RPCS3** - PlayStation 3 emulator
- **RetroArch** - Multi-system emulator (cores downloaded separately)

### Development Environment
Full toolchains installed for:

**Rust**:
- `rust` - Rust compiler
- `rust-analyzer` - LSP server for VSCode
- `rustup` - Rust version manager
- `cargo` - Package manager

**C/C++**:
- `gcc` - GNU C/C++ compiler
- `clang` - LLVM C/C++ compiler
- `lldb` - LLVM debugger
- `gdb` - GNU debugger

**Java**:
- `jdk-openjdk` - Java Development Kit
- `jre-openjdk` - Java Runtime
- `maven` - Build tool
- `gradle` - Build tool

**Python**:
- `python` - Python interpreter
- `python-pip` - Package installer
- `python-pipenv` - Virtual environment manager
- `python-virtualenv` - Virtual environment tool
- `python-poetry` - Dependency manager
- `ipython` - Interactive Python shell
- `python-black` - Code formatter
- `python-pylint` - Linter
- `ruff` - Fast Python linter

**Go**:
- `go` - Go compiler and tools

**Bash**:
- `shellcheck` - Shell script linter
- `shfmt` - Shell script formatter

**Docker**:
- `docker` - Container runtime
- `docker-compose` - Multi-container orchestration

### *arr Media Stack
All *arr services installed from AUR as `-bin` packages (pre-compiled):
- `radarr-bin` - Movies
- `sonarr-bin` - TV Shows  
- `lidarr-bin` - Music
- `readarr-bin` - Books/Comics
- `whisparr-bin` - Adult content
- `prowlarr-bin` - Indexer manager
- `jackett-bin` - Torznab proxy

**Important**: These services need to be enabled MANUALLY after bootstrap:
```bash
# These run as user services, not system services
systemctl --user enable --now radarr
systemctl --user enable --now sonarr
systemctl --user enable --now lidarr
systemctl --user enable --now readarr
systemctl --user enable --now whisparr
systemctl --user enable --now prowlarr
systemctl --user enable --now jackett
```

Web interfaces will be available at:
- Radarr: http://localhost:7878
- Sonarr: http://localhost:8989
- Lidarr: http://localhost:8686
- Readarr: http://localhost:8787
- Whisparr: http://localhost:6969
- Prowlarr: http://localhost:9696
- Jackett: http://localhost:9117

### AUR Packages (Pre-compiled Binaries)
All AUR packages use `-bin` variants where available (faster installation):
- `brave-bin` - Brave browser (pre-built binary)
- `visual-studio-code-bin` - VSCode (Microsoft's official build)
- `discord` - Discord official client
- `heroic-games-launcher-bin` - Epic/GOG launcher
- `obsidian` - Note-taking app
- All *arr packages use `-bin` variants

### Hyprland Extras
Additional Hyprland tools from AUR:
- `hyprpicker` - Color picker
- `hyprpaper` - Wallpaper daemon
- `hypridle` - Idle daemon
- `hyprlock` - Screen locker

You'll also want to configure these via chezmoi.

### Productivity Apps
- **LibreOffice Fresh** - Latest version of LibreOffice suite
- **Obsidian** - Markdown-based note-taking
- **KeePassXC** - Password manager (KDE integration)
- **qBittorrent** - BitTorrent client
- **pcloud-drive** - pCloud storage sync

### Cloud Storage
`pcloud-drive` is installed from AUR. After bootstrap, you'll need to:
1. Launch pcloud
2. Sign in with your account
3. Configure sync folders

### System Services (Auto-enabled)
These services will start automatically at boot:
- **sddm** - Display manager (login screen)
- **NetworkManager** - Network management
- **bluetooth** - Bluetooth support
- **pipewire** - Audio server
- **pipewire-pulse** - PulseAudio compatibility
- **docker** - Container runtime

### Font Coverage
Comprehensive font packages installed:
- `ttf-dejavu` - DejaVu fonts
- `ttf-liberation` - Liberation fonts (Microsoft font alternatives)
- `noto-fonts` - Google Noto fonts (general)
- `noto-fonts-emoji` - Emoji support
- `noto-fonts-cjk` - Chinese/Japanese/Korean support
- `ttf-jetbrains-mono` - JetBrains Mono (coding font)
- `ttf-hack` - Hack font (coding)
- `ttf-font-awesome` - Icon font

### Gaming Performance
Performance optimization tools:
- `gamemode` - CPU governor optimization
- `lib32-gamemode` - 32-bit support
- `mangohud` - Performance overlay
- `lib32-mangohud` - 32-bit support

To use GameMode: `gamemoderun <game>`
To use MangoHUD: `mangohud <game>`
Combined: `gamemoderun mangohud <game>`

### 32-bit Graphics Support
For Steam and Wine games:
- `lib32-vulkan-icd-loader` - 32-bit Vulkan
- `lib32-mesa` - 32-bit Mesa drivers
- `lib32-nvidia-utils` - 32-bit NVIDIA (if using NVIDIA GPU)

**Note**: If you're using AMD or Intel graphics, you may want to remove `lib32-nvidia-utils`.

### Post-Bootstrap TODO
After running `./bootstrap.sh` and rebooting:

1. **Enable *arr services** (if using):
   ```bash
   systemctl --user enable --now radarr sonarr lidarr prowlarr
   ```

2. **Configure pCloud** (if using):
   - Launch pcloud-drive
   - Sign in
   - Set sync folders

3. **Set up RetroArch**:
   - Launch RetroArch
   - Download cores via Online Updater
   - Configure controllers
   - (Your chezmoi config will handle settings)

4. **Select desktop environment**:
   - At SDDM login, click the session switcher
   - Choose "Plasma (Wayland)" for KDE or "Hyprland" to experiment

5. **Configure Docker** (if using):
   ```bash
   sudo usermod -aG docker $USER
   # Log out and back in for group to take effect
   ```

6. **Test joystick support**:
   ```bash
   jstest /dev/input/js0
   ```

7. **Steam setup**:
   - Launch Steam
   - Enable Proton in Settings → Steam Play
   - Install games

### File Sizes and Installation Time
Approximate download sizes:
- Base packages: ~500 MB
- Desktop (KDE + Hyprland): ~2 GB
- Dev tools: ~3 GB
- Gaming: ~5 GB
- AUR packages: ~1 GB

**Total**: ~11-12 GB of downloads

Installation time depends on your internet speed and CPU, but expect:
- With fast internet (100+ Mbps): 30-60 minutes
- With slower internet: 1-3 hours

AUR `-bin` packages are much faster since they're pre-compiled (minutes vs hours).

### Chezmoi Dotfiles
Remember to add your dotfile configurations for:
- Hyprland (`~/.config/hypr/hyprland.conf`)
- Waybar (`~/.config/waybar/`)
- Zellij (`~/.config/zellij/config.kdl`)
- RetroArch (`~/.config/retroarch/retroarch.cfg`)
- Shell configs (`~/.zshrc`)
- Git config (`~/.gitconfig`)

### Graphics Drivers
**IMPORTANT**: The config includes `lib32-nvidia-utils` for NVIDIA GPUs. If you have:
- **AMD GPU**: Remove nvidia package, add `lib32-amdvlk` or `lib32-vulkan-radeon`
- **Intel GPU**: Remove nvidia package, add `lib32-vulkan-intel`

Edit `config/packages/gaming.txt` before running bootstrap.

### KDE vs Hyprland
**KDE (Plasma Wayland)**:
- Full-featured desktop
- Everything works out of the box
- Best for productivity
- Your primary environment

**Hyprland**:
- Tiling window manager
- Requires more configuration
- Great for learning
- Your experimental environment

You can switch between them at the login screen (SDDM session selector).
