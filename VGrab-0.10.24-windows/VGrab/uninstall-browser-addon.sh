#!/usr/bin/env bash
# Removes the VGrab browser add-on's helper and its files.
# Run it in Git Bash:   bash uninstall-browser-addon.sh
set -euo pipefail

stop() { printf '\n%s\n' "$*" >&2; exit 1; }
[ -t 0 ] && trap 'read -r -p "Press Enter to close. " _ || true' EXIT
case "$(uname -s)" in
  MINGW*|MSYS*) ;;
  *) stop "Run this in Git Bash on Windows." ;;
esac

dir="${INSTALL_DIR:-$(cygpath -u "$USERPROFILE")/Apps/VGrab}"
[ ! -e "$dir/Cargo.toml" ] || stop "That folder holds the source code. Nothing was removed."
export VT_DIR="$(cygpath -w "$dir")"

# Only the entries that point into this folder.
powershell.exe -NoProfile -Command '
  $root = if ($env:NATIVE_ROOT) { $env:NATIVE_ROOT } else { "HKCU:\Software" }
  foreach ($k in "$root\Google\Chrome\NativeMessagingHosts\com.vgrab.link",
                 "$root\Chromium\NativeMessagingHosts\com.vgrab.link",
                 "$root\Microsoft\Edge\NativeMessagingHosts\com.vgrab.link",
                 "$root\Mozilla\NativeMessagingHosts\com.vgrab.link") {
    $v = (Get-ItemProperty -Path $k -ErrorAction SilentlyContinue)."(default)"
    if ($v -and $v.StartsWith($env:VT_DIR, [StringComparison]::OrdinalIgnoreCase)) { Remove-Item -Path $k -Force }
  }
  Get-Process vgrab-link -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($env:VT_DIR, [StringComparison]::OrdinalIgnoreCase) } | Stop-Process -Force
  exit 0' </dev/null

rm -f "$dir/addon/VGrab-Link.xpi" "$dir/addon/extension-id.txt" "$dir"/vgrab-link.old*.exe "$dir/vgrab-link.exe" "$dir/link-chromium.json" "$dir/link-firefox.json"
for b in chromium firefox; do
  for f in manifest.json background.js icon16.png icon32.png icon48.png icon128.png; do rm -f "$dir/addon/$b/$f"; done
  rmdir "$dir/addon/$b" 2>/dev/null || true
done
rmdir "$dir/addon" 2>/dev/null || true

echo "The helper and the add-on's files are removed.
One step is left by hand: in each browser, open its extensions page and
remove \"VGrab Link\" from the list. A script is not allowed to do that."
