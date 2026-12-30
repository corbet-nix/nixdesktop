# SPDX-License-Identifier: MIT OR Apache-2.0
# The cterm terminal: the released executables of the cterm repository (`cterm`, the window; `ctermd`, the daemon that keeps
# the shells; `cterm-plugin-host`), fetched by version and checksum; nothing is compiled here.
#
# For a distribution that is NOT NixOS. The files are installed exactly as released: `cterm` names the system loader
# (/lib64/ld-linux-x86-64.so.2) and uses the distribution's own GTK 4 and libadwaita. Do not autoPatchelf or wrap it, unlike
# cbar: a GTK wrapper's variables (GIO_EXTRA_MODULES, XDG_DATA_DIRS, ...) would be inherited by ctermd and so by every shell
# started in the terminal, and a store-linked GTK 4 finds no GPU driver on another distribution. `ctermd` is static.
# The host must have gtk4 and libadwaita installed.
#
# TO MOVE TO A NEW RELEASE: change `version` and `hash` together. The hash is the release's SHA256SUMS line for the archive,
# as SRI: `nix hash convert --hash-algo sha256 --to sri <hex>`.
{
  lib,
  stdenvNoCC,
  fetchurl,
  makeDesktopItem,
  copyDesktopItems,
}:
let
  version = "0.2.0";
in
stdenvNoCC.mkDerivation {
  pname = "cterm";
  inherit version;

  src = fetchurl {
    url = "https://git.corbet.ch/corbet-fsl/cterm/releases/download/v${version}/cterm-v${version}-linux-x86_64.tar.gz";
    hash = "sha256-tU7gLfCRqXXTsbvVTfCytB0+pbEDBSHRJTSpzpxO07A=";
  };

  nativeBuildInputs = [ copyDesktopItems ];

  dontConfigure = true;
  dontBuild = true;
  # keep the released bytes: no stripping, no rewriting of loader or library paths
  dontStrip = true;
  dontPatchELF = true;

  # The release carries no menu entry; the name is the window's application id, so launchers and task lists match them up.
  desktopItems = [
    (makeDesktopItem {
      name = "com.cterm.terminal";
      desktopName = "cterm";
      comment = "Terminal whose shells keep running when the window is closed";
      exec = "cterm";
      icon = "utilities-terminal";
      categories = [ "System" "TerminalEmulator" ];
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/bin cterm ctermd cterm-plugin-host
    install -Dm644 -t $out/share/doc/cterm LICENSE THIRD_PARTY_LICENSES.md README.md
    cp -r LICENSES $out/share/doc/cterm/
    runHook postInstall
  '';

  meta = {
    description = "Terminal emulator whose shells keep running in a daemon";
    homepage = "https://forge.corbet.ch/corbet-fsl/cterm";
    license = lib.licenses.unfreeRedistributable; # FSL-1.1-ALv2
    platforms = [ "x86_64-linux" ];
    mainProgram = "cterm";
  };
}
