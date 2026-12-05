#!/bin/sh
set -eu
SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
EVA_ACTION=install
case "${1:-}" in
    uninstall|--uninstall)
        EVA_ACTION=uninstall
        shift
        ;;
    install|--install)
        shift
        ;;
    -h|--help|help)
        cat <<'EOF'
Usage:
  ./install.sh [THEME PROFILE] [options]
  ./install.sh --uninstall [options]

Without a theme and profile, an interactive terminal opens the theme chooser.
Run ./bin/eva list for available themes. Profiles are 720p, 1080p and 1440p.

Options:
  --gfxmode WIDTHxHEIGHT  Choose an exact firmware graphics mode
  --boot-display MODE    console (default) or the system's normal boot display
  --grub-dir DIRECTORY   Select /boot/grub or /boot/grub2 if both exist
  --dry-run              Preview changes without writing files
  --no-apply             Install only the eva command and theme catalog
  -h, --help             Show this help

The install and uninstall subcommands are also accepted.
After installation, use sudo eva to switch themes or sudo eva uninstall to remove.
EOF
        exit 0
        ;;
esac
exec "$SCRIPT_DIR/bin/eva" "$EVA_ACTION" "$@"
