# Installation and restoration

The themes use GRUB 2's graphical theme format. The Linux installer requires Bash, awk, coreutils, find, grep, diff, flock and an existing GRUB installation with `/etc/default/grub` and `/etc/grub.d/00_header`. Python and jq are not required. It detects `/boot/grub/grub.cfg` or `/boot/grub2/grub.cfg`, and accepts either `grub-mkconfig` / `grub-script-check` or `grub2-mkconfig` / `grub2-script-check`. It does not install GRUB, change firmware entries, install wallpapers, or reboot. By default, it changes Linux display arguments in generated entries to show live boot messages. Use `--boot-display system` for the distribution's normal boot display. See [boot behaviour](BOOT_CONSOLE.md#choose-the-boot-display).

The installer preserves your existing timeout, default boot entry and menu-generation scripts.

GNU awk and mawk are supported. The bundled scripts do not require GNU awk
extensions. Fedora installations use `--no-grubenv-update` when the installed
GRUB generator offers it, so a theme change does not rewrite stored BLS
kernel options. Fedora reads its live BLS records at boot.

The installation paths and available GRUB tools determine whether the installer can run.

If both GRUB directories contain configurations, select the active one explicitly, for example `sudo ./install.sh ramiel 1080p --grub-dir /boot/grub2`. Later operations use the directory recorded in the installed theme's ownership paths. The installer writes the main configuration there, not an EFI forwarding file under `/boot/efi/EFI/`.

The paths below show `/boot/grub`; on systems using `/boot/grub2`, the configuration and active theme use that directory instead.

## Select a theme and graphics mode

The repository includes ready-to-use theme files. Install once from the downloaded folder:

```sh
sudo ./install.sh
```

The interactive chooser asks for a theme and display profile. Installation adds `/usr/local/bin/eva` and a catalog under `/usr/local/share/evangelion`. The catalog includes all validated profiles and the installer scripts and licenses. Only the selected profile goes into `/boot`.

Users can then switch from any directory:

```sh
sudo eva
sudo eva set wunder 1080p
sudo eva set eva02 1080p
sudo eva set ramiel 1080p
sudo eva set ayanami 1080p
sudo eva set soryu 1080p
sudo eva set penpen 1080p
sudo eva set seele 1440p
sudo eva set eva01 1440p --gfxmode 2560x1600
eva list
sudo eva status
```

The chooser defaults to the current theme and profile. `list` requires no root privileges. `status` reports the configured theme, profile, requested graphics mode, boot display and previous choice. It does not claim to measure the framebuffer used by firmware. Long-lived command and catalog files are independent of the original checkout.

Run `sudo ./install.sh --no-apply` to install the command and catalog without changing GRUB. When invoked without arguments in a noninteractive terminal, `install.sh` also installs only the catalog and command. An explicit `choose` requires an interactive terminal. Invalid choices prompt again; EOF or Ctrl-C exits before applying a selection. No extra confirmation follows a valid selection.

Initial direct selection accepts `sudo ./install.sh eva01 1440p`, or the original named options. Add `--dry-run` to any install, switch, rollback or uninstall to see the exact file changes without writing them. For example:

```sh
./install.sh eva01 1440p --gfxmode 2560x1600 --dry-run
sudo eva set wunder 1440p --dry-run
```

Only profiles listed in `themes/catalog.json` with a matching `runtime-ready.json` record, PNG artwork, `theme.txt` and `fonts/*.pf2` can be installed. The installer checks the recorded canvas dimensions and every asset's SHA256, requires every referenced image and at least one valid slice per styled box, and matches theme font names against the names embedded in the packaged PF2 files. Changed, missing or unrecorded assets require a rebuild.

The installer and chooser use Bash and awk to read the JSON asset and ownership records. The boot helper also uses Bash and awk to process generated entries as data. Existing installation records remain compatible. To refresh only the installed command and theme catalog, run `sudo ./install.sh --no-apply` from the updated folder. This preserves the current choice, rollback snapshot and original GRUB settings. It does not change `/boot` immediately, but the next `sudo eva refresh` applies the updated boot helper and the current theme's updated files from that catalog. On systems with the kernel-install hook, a kernel addition or removal runs that refresh automatically.

When upgrading from the older Python-based installer, run `sudo ./install.sh` and select your current theme and profile. That also replaces the installed boot helper. If the theme's runtime files change, the previously installed version becomes the single rollback snapshot, replacing the older saved choice. A catalog-only update leaves the active boot helper in place until a theme is applied or `sudo eva refresh` runs, either manually or through the kernel-install hook.

The three design sizes are `720p`, `1080p` and `1440p`. Graphics mode and design size are separate. A larger mode keeps the design at its native dimensions, centered with padding. For example, `1440p --gfxmode 3840x2160` uses the 2560×1440 design on a 3840×2160 framebuffer. There is no separately scaled 4K design. The installer rejects a mode smaller than the selected design.

Changing only the theme while keeping the same profile preserves the previous requested graphics mode. On first selection or a profile change, 720p selects 1280×720 and 1080p selects 1920×1080. The 1440p profile preserves an existing literal `GRUB_GFXMODE` if both dimensions are at least 2560×1440; otherwise it selects 2560×1440. For example, an existing 2560×1600 mode is preserved. Shell expressions and mode preference lists are not evaluated to choose this default. `--gfxmode` always takes precedence.

Check the available modes using `videoinfo` in real GRUB before a hardware test. A desktop mode does not establish firmware support. The loader returns to a plain console menu if the selected mode cannot initialize. The existing entries and timeout remain usable there.

GRUB 2.14 appends an `auto` fallback internally even when `gfxmode` names one exact mode. The generated loader appends a deliberately invalid mode token, `evangelion_no_auto_fallback`, so a failed exact mode returns an error before GRUB reaches that hidden fallback. The token is an implementation detail, not a mode to enter in the installer.

A dry run only previews changes. It does not copy theme files or activate a theme. To install the reviewed selection, rerun without `--dry-run`, then check the configured choice:

```sh
sudo ./install.sh --theme eva01 --profile 1440p --gfxmode 2560x1600
sudo eva status
```

Reboot when installation has completed successfully and status shows the intended choice. If installation reports an error, resolve it before rebooting. The installer needs write access to the boot destination.

After installation, switch using the persistent command:

```sh
sudo eva set wunder 1440p
```

Selecting the same theme, profile and mode again makes no changes when the owned files and state already match. It also preserves the previous choice for rollback. No duplicate settings or extra backup generations accumulate.

## Fedora Secure Boot fonts

Fedora 45's signed GRUB includes a 16 px Unifont. With Secure Boot on,
GRUB accepts fonts bundled inside its signed EFI image. The default
Fedora installation therefore shows smaller menu labels. Ramiel at 1080p
uses a 25 px font for ordinary entries and a 24 px font for the selection.
[Fedora maintainer's explanation](https://bugzilla.redhat.com/show_bug.cgi?id=2144113#c10)

For larger Ramiel labels on a 1080p display, choose the 720p profile.

```sh
sudo ./install.sh ramiel 720p
```

This selects a 1280×720 boot menu. If the firmware offers that mode and
the display scales it to fill the panel, a 16 px font appears about 24 px
tall. The letter shapes still come from Unifont. Scaling also softens the
artwork. With centered 1:1 display scaling, the labels stay small. Return
to the native 1080p profile with `sudo eva set ramiel 1080p`.

### For owners of custom GRUB images

If you already maintain an owner-signed GRUB image, you can include the exact
fonts. In the `efi_mkimage` step of your matching Fedora GRUB source
package, add the profile's files after Fedora copies `unicode.pf2` and
before it runs `mksquashfs`. With `EVA_SOURCE` set to the absolute path
of your extracted Evangelion package, run these commands in that build
directory.

```sh
profile=ramiel/1080p
mkdir -p "memdisk/fonts/evangelion/$profile"
cp "$EVA_SOURCE/themes/$profile/fonts/"*.pf2 "memdisk/fonts/evangelion/$profile/"
```

Use the module list, EFI prefix and SBAT revocation metadata from the same
Fedora build. Sign the resulting EFI image with your own Secure Boot
signing key. Boot it through Fedora's shim with the signing certificate
enrolled as a Machine Owner Key. Keep the alternate shim and GRUB under a
separate boot entry so the firmware menu can still start the stock Fedora
loader. Rebuild and sign the alternate image after GRUB security updates,
and refresh its shim copy when Fedora updates shim.

Reapply the theme with `sudo ./install.sh ramiel 1080p` from the updated
package. The loader looks up the active profile's embedded fonts when
Fedora's shim enforces Secure Boot. You can repeat the copy step for each
profile you want to include. Normal theme installation requires no signing
tools or key enrollment.

## Horizontal card compatibility

Soryu uses four horizontal cards with wrapped titles and live entry numbers.
Left and Right move between cards; Up and Down also work. Enter opens a
submenu or boots the selected entry. Arrow keys retain normal cursor
movement in the command console and editor. Menus
with more than four entries scroll, and numbers follow the real entries.
Very long titles end with an ellipsis when all available lines are full.
The AUTO BOOT caption, seconds and unit disappear together when the timeout
is cancelled. Empty card positions contain no entry number or text.

The installer enables the packaged `evangelion_cards.mod` on GRUB 2.12 and
2.14 with x86-64 UEFI, and GRUB 2.14 with 32-bit PC BIOS.
The loader checks the installed GRUB version
on every configuration refresh and enables the module only for those version
and platform combinations. Other combinations, including GRUB 2.16, retain the
console menu. The check reads the version reported by `grub-mkconfig`, not the
GRUB image the firmware boots. Some distributions, including Arch Linux, do
not rerun `grub-install` when the GRUB package is upgraded, so the two can
differ. Follow your distribution's bootloader update instructions for your
firmware and Secure Boot setup. Fedora UEFI systems update the bootloader
through the `shim` and GRUB packages; do not run `grub2-install` there. See
[Fedora's UEFI instructions](https://fedoraproject.org/wiki/GRUB_2#Instructions_for_UEFI-based_systems).
No compiler, Python or jq is required. The module uses the
existing GRUB menu model and does not replace the installed GRUB executable.
Other architectures, including 32-bit UEFI, use the console menu. A missing
or rejected card module also returns to the console menu with the original
entries available. Secure Boot configurations that reject unsigned GRUB
modules cannot display the horizontal cards; the installer does not change
Secure Boot or sign boot components.

The module and its complete corresponding source are covered by the
[GNU GPL](NOTICE.md#native-card-menu). The remaining themes use standard
GRUB theme components.

## Exact changes

The dry run prints the complete proposed loader, a unified diff of `/etc/default/grub`, and the size and SHA256 of every runtime file to copy. It performs no writes and does not run configuration generation.

For a 1440p profile in 2560×1600 mode with the default console display, the installer adds this block.

```sh
# BEGIN EVANGELION GRUB (managed; use install.sh --uninstall)
# The late loader selects the theme only after the exact mode succeeds.
GRUB_THEME=""
GRUB_FONT=""
GRUB_GFXMODE="2560x1600"
GRUB_TIMEOUT_STYLE="menu"
# Process the current GRUB generators on every configuration refresh.
if [ -n "${grub_mkconfig_dir-}" ]; then
  export EVANGELION_GRUB_SOURCE_DIR="$grub_mkconfig_dir"
  export EVANGELION_BOOT_DISPLAY=console
  grub_mkconfig_dir='/var/lib/evangelion-grub/boot/grub.d'
fi
# END EVANGELION GRUB
```

Choosing `--boot-display system` sets `EVANGELION_BOOT_DISPLAY=system`. Ayanami and SEELE also export `EVANGELION_NUMBERED_MENU=1` for row numbers.

Prior assignments remain in place. The last managed assignments suppress early theme loading and request the visible menu. The `/etc/grub.d/99_evangelion` hook selects the theme after the exact mode initializes. It normally loads the distro's Unicode font and the profile's PF2 fonts from disk. Keep the distro's Unicode font installed for the console and editor. Fedora with Secure Boot uses fonts embedded in the EFI image. [Fedora Secure Boot fonts](#fedora-secure-boot-fonts)

In `console` mode, the shared generator adds the handoff to generated boot entries during installation and later `grub-mkconfig` runs. In `system` mode, it preserves their boot commands and kernel arguments. It calls the original scripts in order and preserves their files. All themes inherit this behaviour through the installer. The console handoff does not require patched GRUB binaries or modules. Soryu separately includes a native module for its horizontal card menu.

The installer owns these locations:

| Location | Purpose |
| --- | --- |
| `/boot/grub/themes/evangelion/` | One active runtime profile; the manifest tracks individual files |
| `/etc/grub.d/99_evangelion` | Generated executable shell hook emitting the GRUB loader |
| One marked block in `/etc/default/grub` | Theme settings, removable without restoring the entire file |
| `/var/lib/evangelion-grub/boot/` | Shared console generator and Bash/awk helper, used on every menu refresh |
| `/var/lib/evangelion-grub/state.json` | Current choice, original relevant setting lines and owned-file hashes |
| `/var/lib/evangelion-grub/grub.cfg.previous` | Exactly one previous generated configuration, retained for recovery |
| `/var/lib/evangelion-grub/previous/` | One previous runtime snapshot for theme rollback |
| `/etc/kernel/install.d/99-zz-evangelion.install` | Owned kernel-update hook when a kernel-install or BLS directory exists |
| `/usr/local/bin/eva` | Persistent executable command |
| `/usr/local/share/evangelion/` | Manager, all validated profiles and license files |
| `/var/lib/evangelion-grub/manager.json` | Ownership hashes for the installed command and catalog |

`grub-mkconfig` writes a temporary candidate beside the existing `/boot/grub/grub.cfg`. The installer runs `grub-script-check`, checks that the exact generated loader is present, and only then replaces the active configuration. File writes use same-directory temporary files and atomic replacement. Generation, syntax-check and ordinary write failures restore the files changed by that operation. Temporary candidate files are removed on success and failure.

The late loader keeps the selected theme and mode even if distribution
drop-ins, such as Kali's `kali-themes.cfg`, assign different values during
generation. Those distribution files remain untouched. Validation checks
the managed loader, including its GRUB-variable paths, rather than requiring
literal theme or font paths from the distribution header.

`sudo eva refresh` regenerates and validates the boot menu even when the
theme files and settings are unchanged. It picks up changes from the native
GRUB generators while preserving the theme, mode and saved rollback choice.
If the generated configuration is identical, the existing configuration
backup is retained. Kernel-install calls refresh automatically after kernel
additions or removals. On Fedora, GRUB reads the current BLS records for
the active theme and after rollback. See [Fedora BLS entries](BOOT_CONSOLE.md#fedora-bls-entries).

The backup stores one previous generated configuration and rotates only after successful validation. It remains after uninstall. It is an emergency artifact, not the normal uninstall mechanism; blindly copying an old generated file could discard boot-entry changes. Full transaction recovery after power loss or process termination with `SIGKILL` is not implemented. Run installation as a maintenance operation with a recovery path available.

## Roll back a theme choice

```sh
sudo eva rollback --dry-run
sudo eva rollback
```

Rollback restores the previous Evangelion theme, profile, graphics mode and boot-display setting from its verified runtime snapshot. It regenerates configuration using the current system, preserving unrelated settings and boot-entry changes. The outgoing choice becomes the single previous snapshot, so another rollback switches back. A failed rollback restores the state from before that operation.

Manually reapplying the same theme after its runtime files change saves the
old version in that rollback slot. An unchanged selection keeps the slot
intact. `sudo eva refresh` also keeps the existing slot, even when it applies
updated files from the catalog.

The first Evangelion selection has no previous Evangelion choice. Use `uninstall` to restore the pre-Evangelion appearance. Runtime snapshots remain bounded to one previous choice and do not depend on the old package still being available.

## Uninstall

Use the same script that installed the themes:

```sh
sudo ./install.sh --uninstall --dry-run
sudo ./install.sh --uninstall
```

The `uninstall` subcommand is equivalent to `--uninstall`. The installed command also supports removal:

```sh
sudo eva uninstall --dry-run
sudo eva uninstall
```

Uninstall removes the marked block and loader, regenerates the configuration from the current system, and removes owned runtime files, snapshots, command and catalog files whose hashes still match. This restores the prior theme settings while retaining unrelated edits made after installation. Files you modified and files outside the installer's ownership remain in place and are reported. Empty owned directories are removed. Catalog-only uninstall does not touch GRUB. Repeating `./install.sh --uninstall` after removal makes no changes. Installations made with the earlier separate scripts remain removable with this combined script.

If only the `GRUB_THEME`, `GRUB_FONT` or `GRUB_GFXMODE` lines have been removed from an otherwise intact managed block, the installer handles this automatically. Install, switch and rollback recreate the block; uninstall removes it. Settings outside the block remain intact. Dry runs show the proposed changes, and failed configuration generation restores the files as they were before the operation.

Other edits inside the managed defaults block, including changed values, stop the operation before writing anything. Edits to the generated loader also stop the operation. The ownership record contains the original generated block. Reconcile conflicting edits with that record before retrying. Installer switching also refuses to overwrite runtime files you modified. It never deletes another theme directory.

## Theme behavior

EVA-02 shows five rows. Its fixed 01–05 labels mark the visible slots while longer menus scroll. Entry titles come from GRUB. Six Caps provides the condensed entry lettering; symbols and languages outside the font's coverage depend on GRUB's fallback fonts. The countdown uses Intel One Mono and a continuous bar. The reference image's small arrow at the fill endpoint is omitted from the live countdown.

Ramiel shows five rows with Inter lettering and an orange selection marker. Its thin countdown bar and numeric caption disappear when a key cancels automatic boot. Longer menus scroll. Long titles are clipped within the menu width, including some common multiword entries; use GRUB's entry editor to inspect the full title.

Ayanami, Pen-Pen and SEELE each show four rows. Ayanami retains the red corner and underline, Pen-Pen uses the orange footprint, and SEELE uses the red eye and underline. Ayanami and SEELE attach number badges to generated entries, restarting at 01 inside each submenu. Numbers move with their entries when the menu scrolls. Unused rows have no number or divider. GRUB supplies the entry titles, and long titles are clipped at the menu edge. The two-digit artwork covers entries 01 to 99; larger menus remain usable, with later entries shown without a number badge.

Their countdown digits show the actual GRUB timeout. Ayanami's crosses and Pen-Pen's footprints start full and disappear as whole cells from right to left. SEELE keeps all eight small bars and moves a single tall marker from 08 to 01. These positions divide the configured timeout into equal stages; the installer preserves the timeout. A key cancels automatic boot and hides the entire countdown: BOOT IN, the remaining seconds, the unit, outlines, timer labels and shapes. SEELE's small bars remain during an active countdown and disappear when it is cancelled.

The console handoff adds no boot delay, but it does not remove time spent loading the kernel, initramfs or graphics drivers. The menu timeout still applies before an entry is selected.
