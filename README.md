<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Stellar Gun</h1>

*Stellar Gun* (2003) by Scott Cawthon is a space shooter. This runs the Windows version on Linux
with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Stellar Gun.7z`. It is not in the git repository; the zip version of this project
has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `setup.exe` | `b374f037e4b6ac767041966f5553c1fc59c4a70f8941459f429782421a19bea7` |
| `setup.bin` | `18520c3c7a9b8434c4eb8050d1e75bc2bfe6318a613b0caa0a7bfed1736f0d44` |
| `stellargun11.dat` | `52f730b8a18a71c8518bf383182586be37f9a3db47ac64877c9495a26ad99a55` |

Also about 0.4 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/stellar-gun -- install ~/Downloads/"Stellar Gun.7z"
nix run github:KaleniG/stellar-gun
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.stellar-gun = {
  url = "github:KaleniG/stellar-gun";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.stellar-gun.nixosModules.default ];
programs.stellar-gun.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.stellar-gun.homeManagerModules.default ];
programs.stellar-gun.enable = true;
```

Rebuild, then install the game itself once:

```sh
stellar-gun install ~/Downloads/"Stellar Gun.7z"
```

After that, *Stellar Gun* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.stellar-gun = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/StellarGun"
                      # null: ~/.local/share/stellar-gun
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.stellar-gun`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool xwayland gcc-mingw-w64-i686
```

Then, in the folder with this README:

```sh
./stellar-gun install    # with the file or a folder behind it, if it is somewhere else
./stellar-gun menu       # adds it to your app menu
./stellar-gun            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool xorg-x11-server-Xwayland mingw32-gcc
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool xorg-xwayland mingw-w64-gcc
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `Xwayland`, `i686-w64-mingw32-gcc`. Then use the same three commands as for
[Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `stellargun11.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

The mouse aims. Click one of the pictures at the top to start a stage. **Keys.** Arrow keys move,
Enter goes on in menus and texts; Shift and Ctrl are the usual keys for actions in games made with
this engine. In many of them, Ctrl + Y opens a window where you can choose other keys or a gamepad.
Escape or Alt + F4 leaves the game.

All commands:

```
stellar-gun                  start the game
stellar-gun install [FILE]   set everything up
stellar-gun menu             add the game to the app menu (not needed on NixOS)
stellar-gun status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/stellar-gun`; to keep it somewhere else, set
`STELLARGUN_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove everything, delete
that folder and, if you used `menu`, also `~/.local/share/applications/stellar-gun.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/stellar-gun.png`.

## How it works

The game gets a Wine folder of its own, and its file is not changed.

**The setup** of the game has to run, because the game is packed in it. `install` opens it and says
what to click.

**A screen of its own.** The game only has a small window of 1024x768. So the script starts it in an
X server of its own (`Xwayland`), which is just as high and is shown in full screen. This needs a
desktop with Wayland; elsewhere, the game opens in its small window.

**The mouse.** The engine of this game can draw a mouse pointer of its own. Then it holds the real
mouse in the middle of the screen and moves the pointer by as much as the mouse moves away from
there. With a mouse that only knows places, as in a virtual machine, it doesn't move at all.
`mouse/start.c` starts the game with `mouse/mouse.c` loaded into it, which puts the pointer where
the mouse is. This only changes the game in memory.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/stellar-gun/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.

`./make-zip "Stellar Gun.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
