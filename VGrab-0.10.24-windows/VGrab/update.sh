#!/usr/bin/env bash
# Updates VGrab. The files in its folder are replaced, no folder is added.
# Your settings, download list, ffmpeg and videos stay.
#
#   1. Download the new VGrab zip. Leave it in Downloads, or put it in VGrab's
#      folder. Do not extract it.
#   2. In VGrab's folder, in Git Bash:   bash update.sh
#
# A zip somewhere else:   bash update.sh "/d/Somewhere/VGrab-1.2.3-windows.zip"
# If you installed VGrab to another folder and run this from elsewhere, give
# the same INSTALL_DIR as then.
set -euo pipefail

stop() { printf '\n%s\n' "$*" >&2; exit 1; }
version_in() { # the first line of READ ME.txt has it
  [ -f "$1/READ ME.txt" ] || return 0
  head -n 1 "$1/READ ME.txt" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1 || true
}
version_of() { basename "$1" | sed -nE 's/^VGrab-([0-9]+\.[0-9]+\.[0-9]+)-windows.*\.zip$/\1/p'; }
newer() { [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n 1)" = "$1" ]; }
agree() { # nobody there to ask: go on
  [ -t 0 ] || return 0
  printf '\n%s\nVGrab is closed while it is updated. A recording that is running now is stopped.\n' "$1"
  local answer=""
  read -r -p "Update now? Type y or n, then press Enter: " answer || true
  case "$answer" in y|Y|yes|Yes|YES) ;; *) echo "Nothing was changed."; exit 0 ;; esac
}

# All in one piece: this file is replaced, too, while it runs.
main() {
  [ -t 0 ] && trap 'read -r -p "Press Enter to close. " _ || true' EXIT
  case "$(uname -s)" in
    MINGW*|MSYS*) ;;
    *) stop "Run this in Git Bash on Windows, not in WSL, Linux or macOS." ;;
  esac
  local here dir have zip="" best="" v f found new
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  dir="${INSTALL_DIR:-}"
  if [ -z "$dir" ]; then
    dir="$(cygpath -u "$USERPROFILE")/Apps/VGrab"
    # Started from an installed VGrab in some other folder: that is the one.
    if [ ! -f "$here/install.sh" ] && [ -f "$here/vgrab-bar.exe" ]; then dir="$here"; fi
  fi
  [ ! -e "$dir/Cargo.toml" ] || stop "That folder holds the source code, not an installed VGrab."
  have="$(version_in "$dir")"

  # From an extracted zip: that is the new version.
  if [ $# -eq 0 ] && [ -f "$here/install.sh" ] && [ ! "$here" -ef "$dir" ]; then
    v="$(version_in "$here")"
    if [ -n "$have" ] && [ -n "$v" ] && newer "$have" "$v"; then
      stop "This folder has VGrab $v, but $have is installed, which is newer. Nothing was changed."
    fi
    [ ! -f "$dir/vgrab-bar.exe" ] || agree "VGrab ${have:-(version unknown)} is replaced by $v."
    EXISTING=update INSTALL_DIR="$dir" bash "$here/install.sh"
    return
  fi

  [ -f "$dir/vgrab-bar.exe" ] || stop "VGrab is not installed in: $(cygpath -w "$dir")
The first time, extract the zip and run:  bash install.sh"

  if [ $# -gt 0 ]; then
    zip="$1"
    case "$zip" in *\\*|[A-Za-z]:*) zip="$(cygpath -u "$zip")" ;; esac
    [ -f "$zip" ] || stop "This file is not there: $1"
  else
    # The newest one, in VGrab's folder or in Downloads.
    for f in "$dir"/VGrab-*-windows*.zip "$(cygpath -u "$USERPROFILE")/Downloads"/VGrab-*-windows*.zip; do
      [ -f "$f" ] || continue
      v="$(version_of "$f")"
      [ -n "$v" ] || continue
      if [ -z "$best" ] || newer "$v" "$best"; then best="$v"; zip="$f"; fi
    done
    if [ -z "$zip" ] || { [ -n "$have" ] && ! newer "$best" "$have"; }; then
      if [ -f "$dir/install.sh" ] && [ -z "$zip" ]; then
        # Somebody extracted a new version over the installed one.
        EXISTING=update INSTALL_DIR="$dir" bash "$dir/install.sh"
        return
      fi
      echo "No newer version was found. Installed: VGrab ${have:-(version unknown)}.
Download the new zip and leave it in Downloads, or put it in this folder:
  $(cygpath -w "$dir")
Then run update.sh again. You do not need to extract the zip."
      return
    fi
  fi

  # Unpacked inside VGrab's folder, and taken away again afterwards.
  new="$dir/update-files"
  rm -rf -- "$new"
  mkdir -p "$new"
  # shellcheck disable=SC2064
  trap "rm -rf -- $(printf '%q' "$new"); [ ! -t 0 ] || read -r -p 'Press Enter to close. ' _ || true" EXIT
  if command -v unzip >/dev/null 2>&1; then
    unzip -q -o "$zip" -d "$new" </dev/null || stop "The zip could not be opened. Download it again. Nothing was changed."
  else
    VT_ZIP="$(cygpath -w "$zip")" VT_TO="$(cygpath -w "$new")" powershell.exe -NoProfile -Command \
      'try { Expand-Archive -LiteralPath $env:VT_ZIP -DestinationPath $env:VT_TO -Force -ErrorAction Stop } catch { exit 1 }' </dev/null \
      || stop "The zip could not be opened. Download it again. Nothing was changed."
  fi
  found=""
  for f in "$new/install.sh" "$new"/*/install.sh; do
    if [ -f "$f" ] && [ -f "$(dirname "$f")/vgrab-bar.exe" ]; then found="$(dirname "$f")"; break; fi
  done
  [ -n "$found" ] || stop "This zip does not hold VGrab for Windows. Nothing was changed."
  v="$(version_in "$found")"
  if [ -n "$have" ] && [ -n "$v" ] && newer "$have" "$v"; then
    stop "That zip has VGrab $v, but $have is installed, which is newer. Nothing was changed."
  fi
  agree "VGrab ${have:-(version unknown)} is replaced by ${v:-(version unknown)}, from:
  $(cygpath -w "$zip")"
  EXISTING=update INSTALL_DIR="$dir" bash "$found/install.sh"
  echo "
Updated: VGrab ${have:-(version unknown)} -> ${v:-(version unknown)}. You can delete the zip."
}
main "$@"; exit $?
