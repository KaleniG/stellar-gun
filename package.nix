{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
  # Where the game is kept, e.g. "$HOME/Games/StellarGun".
  # null: ~/.local/share/stellar-gun
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "STELLARGUN_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export STELLARGUN_DIR="''${STELLARGUN_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "stellar-gun";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./stellar-gun ./icon.png ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "stellar-gun";
      desktopName = "Stellar Gun";
      comment = "Defend the planet from the ground";
      exec = "stellar-gun";
      icon = "stellar-gun";
      categories = [ "Game" ];
      startupWMClass = "stellargun11.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 stellar-gun $out/bin/stellar-gun
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/stellar-gun.png
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/stellar-gun ${lib.escapeShellArgs wrapperArgs}
  '';

  meta = {
    description = "Setup and launcher for Stellar Gun (2003) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/stellar-gun";
    license = lib.licenses.mit;
    mainProgram = "stellar-gun";
    platforms = [ "x86_64-linux" ];
  };
}
