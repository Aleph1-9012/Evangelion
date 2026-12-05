# Evangelion

Eight Evangelion themes for your GRUB boot menu. Each includes 720p, 1080p and 1440p profiles and a matching 4K wallpaper.

Click a preview to view it at full 2560×1440 resolution.

## Ayanami

[![Ayanami preview](previews/Ayanami.png)](previews/Ayanami.png)

## Soryu

[![Soryu preview](previews/Soryu.png)](previews/Soryu.png)

## Pen-Pen

[![Pen-Pen preview](previews/Pen-Pen.png)](previews/Pen-Pen.png)

## SEELE

[![SEELE preview](previews/SEELE.png)](previews/SEELE.png)

## EVA-01

[![EVA-01 preview](previews/EVA-01.png)](previews/EVA-01.png)

## Wunder

[![Wunder preview](previews/Wunder.png)](previews/Wunder.png)

## EVA-02

[![EVA-02 preview](previews/EVA-02.png)](previews/EVA-02.png)

## Ramiel

[![Ramiel preview](previews/Ramiel.png)](previews/Ramiel.png)

## Install

Requires **Linux** with **GRUB 2**, **Bash**, **awk** and standard Linux command-line tools. Python and jq are not required.

The installer detects `/boot/grub` or `/boot/grub2` and the available GRUB tools. Soryu uses the console menu instead of its cards on GRUB 2.16. See the [compatibility details](docs/ADVANCED.md) for supported versions and platforms.

On Fedora, GRUB reads the live BLS entries at boot, including newly installed kernels. By default, selecting a Fedora Linux entry opens the full-screen console. The entry’s kernel arguments control which messages appear. See [Fedora BLS entries](docs/BOOT_CONSOLE.md#fedora-bls-entries).

On a 1080p display, Fedora 45 users who want larger Ramiel labels with Secure Boot can choose the 720p profile. A display that scales the menu to fill the screen brings the labels close to their original size. See [Fedora Secure Boot fonts](docs/ADVANCED.md#fedora-secure-boot-fonts).

```sh
git clone https://github.com/Aleph1-9012/Evangelion.git
cd Evangelion
sudo ./install.sh
```

Choose a theme and resolution: **720p**, **1080p** or **1440p**. After installation finishes successfully, reboot to see your theme.

Larger display modes can use the 1440p design centered with padding. See the [installation guide](docs/ADVANCED.md) for display options.

Selecting an OS switches to a full-screen console with live boot messages. This is the default for every theme and works with stock GRUB. See [boot behaviour and compatibility](docs/BOOT_CONSOLE.md).

To use your distribution's normal boot display after selection, run `sudo eva refresh --boot-display system`. Return to full-screen messages with `sudo eva refresh --boot-display console`.

## Switch themes

Run this from any folder:

```sh
sudo eva
```

Choose another theme or resolution. Your selection takes effect on the next boot. For direct selection, use `sudo eva set THEME_ID PROFILE`. Run `eva list` to see the available theme IDs and profiles. `sudo eva refresh` rebuilds the boot menu for your current theme, for example after installing an update with `sudo ./install.sh --no-apply`.

## Uninstall

From the Evangelion folder, run:

```sh
sudo ./install.sh --uninstall
```

You can also run `sudo eva uninstall` from any folder. This restores your previous GRUB theme settings.

## Wallpapers

Download the matching 3840×2160 wallpaper and select it in your desktop wallpaper settings:

- [Ayanami wallpaper](wallpapers/Ayanami-wall.png)
- [Soryu wallpaper](wallpapers/Soryu-wall.png)
- [Pen-Pen wallpaper](wallpapers/Pen-Pen-wall.png)
- [SEELE wallpaper](wallpapers/SEELE-wall.png)
- [EVA-01 wallpaper](wallpapers/EVA01-wall.png)
- [Wunder wallpaper](wallpapers/Wunder-wall.png)
- [EVA-02 wallpaper](wallpapers/EVA-02-wall.png)
- [Ramiel wallpaper](wallpapers/Ramiel-wall.png)

For more options, rollback and known limitations, read the [installation guide](docs/ADVANCED.md).

[License](LICENSE) · [Artwork and font notices](docs/NOTICE.md)
