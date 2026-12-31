#!/usr/bin/env bash
# Removes VGrab: the program, its settings and its "Start with Windows" entry.
# Videos you downloaded are never touched.
# Run it in Git Bash:   bash uninstall.sh
# If you installed to another folder, give the same INSTALL_DIR as then.
set -euo pipefail

stop() { printf '\n%s\n' "$*" >&2; exit 1; }
copy="${VT_UNINSTALL_COPY:-}"
trap '[ -z "$copy" ] || rm -rf -- "$copy"; [ ! -t 0 ] || read -r -p "Press Enter to close. " _ || true' EXIT

case "$(uname -s)" in
  MINGW*|MSYS*) ;;
  *) stop "Run this in Git Bash on Windows, not in WSL, Linux or macOS." ;;
esac

dir="${INSTALL_DIR:-$(cygpath -u "$USERPROFILE")/Apps/VGrab}"
[ ! -e "$dir/Cargo.toml" ] || stop "That folder holds the source code, not an installed VGrab. Nothing was removed."
[ -f "$dir/vgrab-bar.exe" ] || stop "VGrab was not found in: $dir
If you installed it somewhere else, run:  INSTALL_DIR=\"/c/that/folder\" bash uninstall.sh"

# Run from VGrab's own folder, this file is removed as well: go on from a copy.
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -z "$copy" ] && [ "$here" -ef "$dir" ]; then
  copy="$(mktemp -d)"
  cp -f "$here"/uninstall*.sh "$copy/"
  cd /
  VT_UNINSTALL_COPY="$copy" INSTALL_DIR="$dir" exec bash "$copy/uninstall.sh"
fi

export VT_BAR="$(cygpath -w "$dir/vgrab-bar.exe")" VT_APP="$(cygpath -w "$dir/vgrab-app.exe")"
running() {
  powershell.exe -NoProfile -Command \
    'if (Get-Process vgrab-bar, vgrab-app -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $env:VT_BAR -or $_.Path -eq $env:VT_APP }) { "yes" } else { "no" }' </dev/null | tr -d '\r'
}
if [ "$(running)" = yes ]; then
  echo "Closing VGrab..."
  "$dir/vgrab-bar.exe" --exit || true
  powershell.exe -NoProfile -Command \
    'Get-Process vgrab-app -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $env:VT_APP } | Stop-Process -Force; exit 0' </dev/null
  for _ in 1 2 3 4 5 6 7 8 9 10; do [ "$(running)" = yes ] || break; sleep 1; done
  [ "$(running)" = no ] || stop "VGrab is still running. Right-click its button, choose \"Close the VGrab button\", and try again. Nothing was removed."
fi

# Only the start-up entry that points to this copy.
powershell.exe -NoProfile -Command '
  $run = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
  $entry = (Get-ItemProperty $run -ErrorAction SilentlyContinue)."VGrab"
  if ($entry -and $entry.Trim([char]34) -eq $env:VT_BAR) {
    Remove-ItemProperty $run "VGrab"
    Remove-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run" "VGrab" -ErrorAction SilentlyContinue
  }
  exit 0' </dev/null

# The desktop shortcut, only if it opens this copy.
powershell.exe -NoProfile -Command '
  $desk = if ($env:DESKTOP_DIR) { $env:DESKTOP_DIR } else { [Environment]::GetFolderPath("Desktop") }
  $file = Join-Path $desk "VGrab.lnk"
  if ((Test-Path -LiteralPath $file) -and (New-Object -ComObject WScript.Shell).CreateShortcut($file).TargetPath -eq $env:VT_BAR) { Remove-Item -LiteralPath $file }
  exit 0' </dev/null

# The browser add-on's helper, if it was set up.
if [ -f "$dir/vgrab-link.exe" ] && [ -f "$here/uninstall-browser-addon.sh" ]; then
  INSTALL_DIR="$dir" bash "$here/uninstall-browser-addon.sh" </dev/null || true
fi

# Only VGrab's own files; anything else in the folder stays.
for name in vgrab-bar.exe vgrab-app.exe vgrab.exe ffmpeg.exe rules.json "READ ME.txt" "READ ME - Windows Defender.txt" "READ ME - Browser extension.txt" "LICENSE.txt" "OTHER LICENSES.txt" \
  install.sh update.sh uninstall.sh install-browser-addon.sh uninstall-browser-addon.sh; do
  rm -f "$dir/$name"
done

# Settings, the download list and the window's own browser data.
data="$(cygpath -u "$LOCALAPPDATA")/VGrab"
case "$data" in
  */VGrab) [ ! -d "$data" ] || rm -rf -- "$data" ;;
esac

if rmdir "$dir" 2>/dev/null; then
  echo "VGrab is removed."
elif [ -z "$(ls -A "$dir")" ]; then
  echo "VGrab is removed. Its empty folder is still open in a window. You can delete it: $(cygpath -w "$dir")"
else
  echo "VGrab is removed. The folder was kept because it holds other files: $(cygpath -w "$dir")"
fi
echo "Videos you downloaded were not touched."
