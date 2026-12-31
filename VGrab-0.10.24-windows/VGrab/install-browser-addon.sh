#!/usr/bin/env bash
# Sets up the VGrab browser add-on ("VGrab Link") for Chrome, Edge and Firefox.
# The add-on does one thing: when you click its button, the page you are looking
# at is sent to VGrab, which opens and finds the video.
# Run it in Git Bash, after install.sh:   bash install-browser-addon.sh
# If you installed VGrab to another folder, give the same INSTALL_DIR as then.
set -euo pipefail

stop() { printf '\n%s\n' "$*" >&2; exit 1; }
[ -t 0 ] && trap 'read -r -p "Press Enter to close. " _ || true' EXIT

case "$(uname -s)" in
  MINGW*|MSYS*) ;;
  *) stop "This is for Windows. Run it in Git Bash, not in WSL, Linux or macOS." ;;
esac

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dir="${INSTALL_DIR:-$(cygpath -u "$USERPROFILE")/Apps/VGrab}"
[ -f "$dir/vgrab-app.exe" ] || stop "VGrab is not installed in: $dir
Install it first:  bash install.sh"
for need in vgrab-link.exe addon/chromium/manifest.json addon/firefox/manifest.json addon/extension-id.txt; do
  [ -f "$here/$need" ] || stop "$need is not beside this script. Extract the whole zip first."
done
id="$(tr -d '\r\n ' < "$here/addon/extension-id.txt")"
case "$id" in *[!a-p]*|"") stop "addon/extension-id.txt is damaged." ;; esac

# 1. The add-on's files and the small helper the browser talks to.
mkdir -p "$dir/addon"
# A browser may still have the old helper open. Windows does not let it be
# overwritten then, but it can be moved aside.
rm -f "$dir"/vgrab-link.old*.exe 2>/dev/null || true
if [ ! "$here" -ef "$dir" ]; then # run from VGrab's own folder, everything is there
  [ ! -f "$dir/vgrab-link.exe" ] || mv -f "$dir/vgrab-link.exe" "$dir/vgrab-link.old$$.exe"
  cp -f "$here/vgrab-link.exe" "$dir/vgrab-link.exe"
  rm -f "$dir"/vgrab-link.old*.exe 2>/dev/null || true
  cp -f "$here/addon/extension-id.txt" "$dir/addon/extension-id.txt"
  for b in chromium firefox; do
    mkdir -p "$dir/addon/$b"
    cp -f "$here/addon/$b/"* "$dir/addon/$b/"
  done
fi

# The add-on as signed by Mozilla, once there is one: Firefox keeps that for good.
signed=""
if [ -f "$here/addon/VGrab-Link.xpi" ]; then
  [ "$here" -ef "$dir" ] || cp -f "$here/addon/VGrab-Link.xpi" "$dir/addon/VGrab-Link.xpi"
  signed="$(cygpath -w "$dir/addon/VGrab-Link.xpi")"
fi

# 2. Tell each browser where the helper is. Only this user's settings are touched.
export VT_DIR="$(cygpath -w "$dir")" VT_ID="$id"
powershell.exe -NoProfile -Command '
  $helper = Join-Path $env:VT_DIR "vgrab-link.exe"
  $base = @{ name = "com.vgrab.link"; description = "VGrab Link helper"; path = $helper; type = "stdio" }
  $chromium = $base.Clone(); $chromium.allowed_origins = @("chrome-extension://$($env:VT_ID)/")
  $firefox  = $base.Clone(); $firefox.allowed_extensions = @("link@vgrab.app")
  $utf8 = New-Object Text.UTF8Encoding $false
  $cFile = Join-Path $env:VT_DIR "link-chromium.json"; [IO.File]::WriteAllText($cFile, ($chromium | ConvertTo-Json), $utf8)
  $fFile = Join-Path $env:VT_DIR "link-firefox.json";  [IO.File]::WriteAllText($fFile, ($firefox  | ConvertTo-Json), $utf8)
  $root = if ($env:NATIVE_ROOT) { $env:NATIVE_ROOT } else { "HKCU:\Software" }
  $keys = @{
    "$root\Google\Chrome\NativeMessagingHosts\com.vgrab.link"  = $cFile
    "$root\Chromium\NativeMessagingHosts\com.vgrab.link"       = $cFile
    "$root\Microsoft\Edge\NativeMessagingHosts\com.vgrab.link" = $cFile
    "$root\Mozilla\NativeMessagingHosts\com.vgrab.link"        = $fFile
  }
  foreach ($k in $keys.Keys) { New-Item -Path $k -Force | Out-Null; Set-ItemProperty -Path $k -Name "(default)" -Value $keys[$k] }
  exit 0' </dev/null

# install.sh needs only this much.
if [ -n "${HELPER_ONLY:-}" ]; then exit 0; fi

folder_c="$(cygpath -w "$dir/addon/chromium")"
folder_f="$(cygpath -w "$dir/addon/firefox")"
# Each browser needs its own folder: Firefox refuses the Chrome one, and the
# other way round. So ask which browser, and give only that folder.
which="${BROWSER_CHOICE:-}"
if [ -z "$which" ] && [ -t 0 ]; then
  printf '\nWhich browser do you use?\n  1  Chrome\n  2  Edge\n  3  Firefox\n'
  read -r -p "Type 1, 2 or 3 and press Enter (just Enter shows all): " which || true
fi
case "$which" in 1|2|3) ;; *) which=all ;; esac
case "$which" in
  1|2) printf '%s' "$folder_c" | clip.exe 2>/dev/null || true; clip="
       (it is on your clipboard, ready to paste)" ;;
  3)   printf '%s' "$folder_f\\" | clip.exe 2>/dev/null || true; clip="
       (it is on your clipboard)" ;;
  *)   clip="" ;;
esac

cat <<TEXT

The helper is set up for Chrome, Edge and Firefox.

One step is left, and it has to be done by hand: adding the add-on in the
browser. Browsers do not let a script add an add-on for you; only a person,
or the browser's own store, may do that.
TEXT
case "$which" in 1|all) cat <<TEXT

CHROME
  1. Type  chrome://extensions  in the address bar and press Enter.
  2. Turn on "Developer mode" (switch at the top right).
  3. Click "Load unpacked" and choose this folder:
       $folder_c$clip
TEXT
;; esac
case "$which" in 2|all) cat <<TEXT

EDGE
  1. Type  edge://extensions  in the address bar and press Enter.
  2. Turn on "Developer mode" (switch at the left).
  3. Click "Load unpacked" and choose this folder:
       $folder_c$clip
TEXT
;; esac
if [ -n "$signed" ]; then
  case "$which" in 3|all) cat <<TEXT

FIREFOX
  Firefox opens now and asks whether to add VGrab Link.
    1. Tick the box for private windows, if you use them.
    2. Click "Add".
  It stays installed, also after closing Firefox. If nothing opens, drag this
  file into a Firefox window:
       $signed
TEXT
  if [ "$which" = 3 ]; then
    VT_XPI="$signed" powershell.exe -NoProfile -Command 'try { Start-Process firefox -ArgumentList ("`"" + $env:VT_XPI + "`"") -ErrorAction Stop } catch {}; exit 0' </dev/null || true
  fi
  ;; esac
else case "$which" in 3|all) cat <<TEXT

FIREFOX  (not the "chromium" folder: Firefox refuses that one)
  1. Type  about:debugging#/runtime/this-firefox  in the address bar.
  2. Click "Load Temporary Add-on...". A window opens to pick a file.
  3. Paste this folder into the "File name" box and press Enter:
       $folder_f\\$clip
  4. The folder is open now. Click on  manifest.json  and then on "Open".
  5. Do you always browse in private windows? Then Firefox keeps the add-on
     out until you allow it: open  about:addons , click VGrab Link, and
     set "Run in Private Windows" to Allow.
     If "Run on sites with restrictions" is listed there, set it to Allow too.
  6. No button at the top right? Click the puzzle piece, then the cog beside
     VGrab Link, and choose "Pin to Toolbar".
  Firefox removes an add-on loaded this way each time it closes. To stay, it
  must first be signed by Mozilla, which has not been done yet.
TEXT
;; esac; fi
cat <<TEXT

Afterwards: open a page with a video and click the VGrab Link button in the
browser. VGrab opens and looks for the video by itself. Only the page you
click on is sent; nothing is sent until you click.
In Chrome and Edge the button is behind the puzzle piece; the pin beside it
keeps it in view.
TEXT
