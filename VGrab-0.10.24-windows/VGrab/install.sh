#!/usr/bin/env bash
# Installs VGrab for the current user. No administrator rights needed.
# Run it in Git Bash:   bash install.sh
# Another folder:       INSTALL_DIR="/d/Tools/VGrab" bash install.sh
set -euo pipefail

stop() { printf '\n%s\n' "$*" >&2; exit 1; }
# Opened by double-click, the window would close before the message can be read.
[ -t 0 ] && trap 'read -r -p "Press Enter to close. " _ || true' EXIT

case "$(uname -s)" in
  MINGW*|MSYS*) ;;
  *) stop "This installer is for Windows 11. Run it in Git Bash (https://git-scm.com/download/win), not in WSL, Linux or macOS." ;;
esac

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dir="${INSTALL_DIR:-$(cygpath -u "$USERPROFILE")/Apps/VGrab}"
[ ! -e "$dir/Cargo.toml" ] || stop "That folder holds the source code. Choose another install folder."
# Extracted right into the folder VGrab is installed in: the files are there already.
in_place=""
[ ! "$dir" -ef "$here" ] || in_place=yes
blocked() {
  mkdir -p "$dir"
  echo "
vgrab-app.exe is missing or cannot be opened. Windows Security may have
blocked it. VGrab is new and not signed, so it can be taken for something
harmful by mistake. Only allow it if you downloaded VGrab from this GitHub:
     https://github.com/paulkdev-1
If you got it anywhere else, or are not sure, leave it blocked.

TRY THIS FIRST, in Windows Security > Virus & threat protection:
  1. Protection history: open the entry for vgrab-app.exe,
     then Actions > Restore.
  2. Manage settings > Add or remove exclusions > Add an exclusion > File.
     Pick vgrab-app.exe in the folder it was restored to.
  3. Run install.sh again. If Windows then blocks the installed copy, do
     the same for:
     $(cygpath -w "$dir/vgrab-app.exe")

ONLY IF THAT DOES NOT WORK, tell Windows not to scan VGrab's folder:
  1. In the same place, choose Folder instead of File, and pick
     (it is there already):
     $(cygpath -w "$dir")
  2. Make a folder named setup inside it, extract the whole zip there, and
     run install.sh from there. You can delete setup afterwards.

Do not choose \"File type\" or \"Process\". Windows no longer checks what you
exclude, so do not save downloads in that folder."
  exit 1
}
[ -f "$here/vgrab-app.exe" ] || [ ! -f "$here/vgrab-bar.exe" ] || blocked
for name in vgrab-bar.exe vgrab-app.exe; do
  [ -f "$here/$name" ] || stop "$name is not beside this script. Extract the whole zip first."
done

running() { # name -> here | elsewhere | no
  VT_EXE="$(cygpath -w "$dir/$1.exe")" VT_NAME="$1" powershell.exe -NoProfile -Command \
    '$p = @(Get-Process $env:VT_NAME -ErrorAction SilentlyContinue)
     if ($p | Where-Object { $_.Path -eq $env:VT_EXE }) { "here" } elseif ($p) { "elsewhere" } else { "no" }' </dev/null | tr -d '\r'
}
stop_window() { # the window program has no --exit; close only the copy in this folder
  VT_EXE="$(cygpath -w "$dir/vgrab-app.exe")" powershell.exe -NoProfile -Command \
    'Get-Process vgrab-app -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $env:VT_EXE } | Stop-Process -Force; exit 0' </dev/null
}

# VGrab is there already: update it, or start all over? With nobody there to
# answer, it is updated. EXISTING=update or EXISTING=fresh answers beforehand.
version_in() { # the first line of READ ME.txt has it
  [ -f "$1/READ ME.txt" ] || return 0
  head -n 1 "$1/READ ME.txt" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1 || true
}
yes_or_no() { # asks until it gets an answer; no answer at all counts as no
  local a=""
  while read -r -p "$1 Type y or n, then press Enter: " a; do
    case "$a" in y|Y|yes|Yes|YES) return 0 ;; n|N|no|No|NO) return 1 ;; esac
  done
  return 1
}
data="$(cygpath -u "$LOCALAPPDATA")/VGrab"
fresh=""
if [ -f "$dir/vgrab-bar.exe" ] && [ -z "$in_place" ]; then
  have="$(version_in "$dir")" this="$(version_in "$here")"
  choice="${EXISTING:-}"
  if [ -z "$choice" ] && { [ -t 0 ] || [ -n "${ASK_ANYWAY:-}" ]; }; then
    if [ -n "$have" ] && [ "$have" = "$this" ]; then what="VGrab $have is already installed, the same version as this one."; ask="Install it again over the old files?"
    elif [ -n "$have" ] && [ -n "$this" ] && [ "$(printf '%s\n%s\n' "$have" "$this" | sort -V | tail -n 1)" = "$have" ]; then
      what="VGrab $have is already installed. That is NEWER than this one, $this."; ask="Go back to the older $this?"
    else what="VGrab ${have:-(version unknown)} is already installed."; ask="Update it to ${this:-this version}?"; fi
    echo "
$what
  $(cygpath -w "$dir")
VGrab is closed for this. A recording that is running now is stopped.

1. Only the program is replaced. Your settings and download list stay."
    if yes_or_no "$ask"; then choice=update
    else
      echo "
2. Or replace everything and start as new. THIS ERASES your settings, your
   download list and what VGrab learned. It cannot be undone.
   Your videos and ffmpeg.exe stay."
      if yes_or_no "Erase those and install $this as new?"; then choice=fresh
      else echo "
Nothing was changed."; exit 0; fi
    fi
  fi
  case "$choice" in
    ""|update) ;;
    fresh) fresh=yes ;;
    *) stop "EXISTING can be update or fresh." ;;
  esac
fi

mkdir -p "$dir"
if [ "$(running vgrab-bar)" = here ]; then
  echo "Closing the running VGrab button..."
  "$dir/vgrab-bar.exe" --exit
  for _ in 1 2 3 4 5 6 7 8 9 10; do [ "$(running vgrab-bar)" = here ] || break; sleep 1; done
  [ "$(running vgrab-bar)" != here ] || stop "The VGrab button is still running. Right-click it, choose \"Close the VGrab button\", and try again."
fi
if [ "$(running vgrab-app)" = here ]; then
  if [ -n "$fresh" ]; then echo "Closing the VGrab window."
  else echo "Closing the VGrab window. Downloads that were running are paused and continue from where they were."; fi
  stop_window
  for _ in 1 2 3 4 5; do [ "$(running vgrab-app)" = here ] || break; sleep 1; done
fi

[ -r "$here/vgrab-app.exe" ] || blocked
if [ -n "$fresh" ]; then
  case "$data" in
    */VGrab)
      for _ in 1 2 3 4 5 6; do # its browser needs a moment to let go of the files
        rm -rf -- "$data" 2>/dev/null || true
        [ -e "$data" ] || break
        sleep 1
      done
      if [ -e "$data" ]; then echo "Note: some old settings could not be removed: $(cygpath -w "$data")"
      else echo "Your old settings and download list are removed."; fi ;;
  esac
fi
if [ -z "$in_place" ]; then
  cp -f "$here/vgrab-bar.exe" "$dir/vgrab-bar.exe"
  cp -f "$here/vgrab-app.exe" "$dir/vgrab-app.exe" || blocked
fi
sleep 2 # an antivirus needs a moment to look at a new file
head -c 2 "$dir/vgrab-app.exe" >/dev/null 2>&1 || blocked
for name in vgrab.exe rules.json "READ ME.txt" "READ ME - Windows Defender.txt" "READ ME - Browser extension.txt" "LICENSE.txt" "OTHER LICENSES.txt" \
  update.sh uninstall.sh install-browser-addon.sh uninstall-browser-addon.sh; do
  [ -n "$in_place" ] || [ ! -f "$here/$name" ] || cp -f "$here/$name" "$dir/"
done
# ffmpeg joins picture and sound. It is a separate program and is copied only if you put it beside this script.
if [ -z "$in_place" ] && [ -f "$here/ffmpeg.exe" ]; then
  cp -f "$here/ffmpeg.exe" "$dir/ffmpeg.exe"
fi
echo "Installed in: $(cygpath -w "$dir")"

# VGrab was called VTrace up to 0.10.23, and VidTrace up to 0.10.12. The settings,
# the download list and what it learned are copied over from the newest of these.
# The old program goes only if you say so. Downloaded videos are never touched.
want="${SHORTCUT:-}"
apps="${OLD_APPS:-$(cygpath -u "$USERPROFILE")/Apps}"
local_data="$(cygpath -u "$LOCALAPPDATA")"
remove_old() { # only what the old installer put there; anything else stays
  local b f
  for f in "$low-bar.exe" "$low-app.exe" "$low-link.exe" "$low.exe" ffmpeg.exe rules.json link-chromium.json link-firefox.json \
    "READ ME.txt" "READ ME - Windows Defender.txt" "READ ME - Browser extension.txt" "LICENSE.txt" "OTHER LICENSES.txt" \
    install.sh update.sh uninstall.sh install-browser-addon.sh uninstall-browser-addon.sh addon/extension-id.txt "addon/$name-Link.xpi"; do
    [ "$f" != ffmpeg.exe ] || [ -f "$dir/ffmpeg.exe" ] || continue
    rm -f "$old/$f" 2>/dev/null || true
  done
  for b in chromium firefox; do
    for f in manifest.json background.js icon16.png icon32.png icon48.png icon128.png; do rm -f "$old/addon/$b/$f"; done
    rmdir "$old/addon/$b" 2>/dev/null || true
  done
  rmdir "$old/addon" 2>/dev/null || true
  powershell.exe -NoProfile -Command '
    $root = if ($env:NATIVE_ROOT) { $env:NATIVE_ROOT } else { "HKCU:\Software" }
    foreach ($b in "Google\Chrome", "Chromium", "Microsoft\Edge", "Mozilla") {
      $k = "$root\$b\NativeMessagingHosts\com.$($env:VT_LOW).link"
      $v = (Get-ItemProperty -Path $k -ErrorAction SilentlyContinue)."(default)"
      if ($v -and (Split-Path $v) -eq $env:VT_OLD) { Remove-Item -Path $k -Force }
    }
    $desk = if ($env:DESKTOP_DIR) { $env:DESKTOP_DIR } else { [Environment]::GetFolderPath("Desktop") }
    $file = Join-Path $desk "$($env:VT_NAME).lnk"
    if ((Test-Path -LiteralPath $file) -and (Split-Path (New-Object -ComObject WScript.Shell).CreateShortcut($file).TargetPath) -eq $env:VT_OLD) { Remove-Item -LiteralPath $file }
    exit 0' </dev/null
  case "$olddata" in */VTrace|*/VidTrace) rm -rf -- "$olddata" 2>/dev/null || true ;; esac
  if rmdir "$old" 2>/dev/null || [ ! -e "$old" ]; then echo "The old $name is removed."
  else echo "The old $name is removed. Its folder was kept, because it holds other files or is open in a window:
  $VT_OLD"; fi
}
came_from=""
for name in VTrace VidTrace; do
  low="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')"
  old="$apps/$name"
  olddata="$local_data/$name"
  if [ ! -f "$old/$low-bar.exe" ] || [ -e "$old/Cargo.toml" ]; then continue; fi
  [ -n "$came_from" ] || came_from="$name"
  export VT_NAME="$name" VT_LOW="$low" VT_OLD="$(cygpath -w "$old")" VT_NEWBAR="$(cygpath -w "$dir/vgrab-bar.exe")"
  old_runs() {
    powershell.exe -NoProfile -Command \
      'if (Get-Process "$($env:VT_LOW)-bar", "$($env:VT_LOW)-app" -ErrorAction SilentlyContinue | Where-Object { $_.Path -and (Split-Path $_.Path) -eq $env:VT_OLD }) { "yes" } else { "no" }' </dev/null | tr -d '\r'
  }
  if [ "$(old_runs)" = yes ]; then
    echo "Closing the old $name..."
    "$old/$low-bar.exe" --exit || true
    powershell.exe -NoProfile -Command \
      'Get-Process "$($env:VT_LOW)-app" -ErrorAction SilentlyContinue | Where-Object { $_.Path -and (Split-Path $_.Path) -eq $env:VT_OLD } | Stop-Process -Force; exit 0' </dev/null
    for _ in 1 2 3 4 5 6 7 8 9 10; do [ "$(old_runs)" = yes ] || break; sleep 1; done
    [ "$(old_runs)" = no ] || stop "The old $name is still running. Right-click its button, choose to close or remove it, and run install.sh again."
  fi
  if [ -z "$fresh" ] && [ -d "$olddata" ] && [ ! -e "$data" ]; then
    rm -rf -- "$data.copying"
    mkdir -p "$data.copying"
    for f in "$olddata"/*; do [ ! -f "$f" ] || cp -f "$f" "$data.copying/"; done
    mv "$data.copying" "$data"
    echo "Copied from $name, the old name: your settings, download list and what it learned."
  fi
  # "Start with Windows", if it was on, now starts VGrab. Two buttons would be one too many.
  powershell.exe -NoProfile -Command '
    $run = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
    $entry = (Get-ItemProperty $run -ErrorAction SilentlyContinue).($env:VT_NAME)
    if ($entry -and $entry.Trim([char]34) -eq (Join-Path $env:VT_OLD "$($env:VT_LOW)-bar.exe")) {
      Set-ItemProperty $run "VGrab" ([char]34 + $env:VT_NEWBAR + [char]34)
      Remove-ItemProperty $run $env:VT_NAME
      Remove-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run" $env:VT_NAME -ErrorAction SilentlyContinue
    }
    exit 0' </dev/null
  [ -f "$dir/ffmpeg.exe" ] || [ ! -f "$old/ffmpeg.exe" ] || cp -f "$old/ffmpeg.exe" "$dir/ffmpeg.exe"
  # Who had a shortcut on the desktop gets one for VGrab.
  if [ -z "$want" ]; then
    want="$(powershell.exe -NoProfile -Command '
      $desk = if ($env:DESKTOP_DIR) { $env:DESKTOP_DIR } else { [Environment]::GetFolderPath("Desktop") }
      if (Test-Path -LiteralPath (Join-Path $desk "$($env:VT_NAME).lnk")) { "yes" }' </dev/null | tr -d '\r')"
  fi

  gone="${REMOVE_OLD:-}"
  if [ -z "$gone" ] && { [ -t 0 ] || [ -n "${ASK_ANYWAY:-}" ]; }; then
    echo "
The old $name is still on this PC, under its old name:
  $VT_OLD
VGrab has its own copy of your settings and download list, and does not need it.
Your videos stay."
    if yes_or_no "Remove the old $name?"; then gone=yes; else gone=no; fi
  fi
  if [ "$gone" = yes ]; then remove_old
  else echo "The old $name is kept: $VT_OLD"; fi
done

# What the browser button needs on this PC. The button itself is added in the browser.
helper=""
if [ -f "$here/install-browser-addon.sh" ] && [ -f "$here/vgrab-link.exe" ]; then
  if HELPER_ONLY=1 INSTALL_DIR="$dir" bash "$here/install-browser-addon.sh" </dev/null; then helper=yes
  else echo "Note: the helper for the browser button could not be set up. Run install-browser-addon.sh to try again."; fi
fi

# Installed in a folder of its own next to VGrab's: use a copy of that one.
if [ ! -f "$dir/ffmpeg.exe" ] && [ -f "$dir/../ffmpeg/ffmpeg.exe" ]; then
  cp -f "$dir/../ffmpeg/ffmpeg.exe" "$dir/ffmpeg.exe"
fi
if [ ! -f "$dir/ffmpeg.exe" ] && ! command -v ffmpeg >/dev/null 2>&1; then
  echo "
Note: ffmpeg was not found. VGrab needs it to join picture and sound.
Copy ffmpeg.exe into the folder above. Until then, videos whose sound comes separately cannot be saved."
fi

# A shortcut on the desktop, to open VGrab again after its button was closed.
# Asked once: one that is there already is only pointed at this copy.
export VT_BAR_NEW="$(cygpath -w "$dir/vgrab-bar.exe")"
shortcut() {
  VT_DO="$1" powershell.exe -NoProfile -Command '
    $desk = if ($env:DESKTOP_DIR) { $env:DESKTOP_DIR } else { [Environment]::GetFolderPath("Desktop") }
    $file = Join-Path $desk "VGrab.lnk"
    if ($env:VT_DO -eq "look") { if (Test-Path -LiteralPath $file) { "yes" } else { "no" }; exit 0 }
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($file)
    if ((Test-Path -LiteralPath $file) -and (Split-Path $s.TargetPath -Leaf) -ne "vgrab-bar.exe") { exit 3 }
    $s.TargetPath = $env:VT_BAR_NEW
    $s.Arguments = "--open"
    $s.WorkingDirectory = Split-Path $env:VT_BAR_NEW
    $s.IconLocation = (Join-Path (Split-Path $env:VT_BAR_NEW) "vgrab-app.exe") + ",0"
    $s.Description = "Opens VGrab and puts its button on the taskbar"
    $s.Save()' </dev/null | tr -d '\r'
}
if [ -z "$want" ]; then
  if [ "$(shortcut look)" = yes ]; then want=yes
  elif [ -t 0 ]; then
    echo "
If you ever quit VGrab, a shortcut on your desktop opens it again."
    read -r -p "Make a VGrab shortcut on your desktop? Type y or n, then press Enter: " want || true
  fi
fi
case "$want" in
  y|Y|yes|Yes|YES)
    if shortcut make; then echo "The VGrab shortcut is on your desktop."
    else echo "Note: the desktop shortcut could not be made. VGrab itself is installed."; fi ;;
esac

if [ -n "${NO_START:-}" ]; then
  echo "Not started, as asked."
elif [ "$(running vgrab-bar)" = elsewhere ]; then
  echo "Another copy of the VGrab button is running. Close it, then open vgrab-bar.exe in that folder."
else
  # Started through Windows, so no helper shell is left waiting behind it.
  VT_EXE="$(cygpath -w "$dir/vgrab-bar.exe")" powershell.exe -NoProfile -Command 'Start-Process -FilePath $env:VT_EXE -WorkingDirectory (Split-Path $env:VT_EXE)' </dev/null
  echo "VGrab is starting. Look for its button on the taskbar, left of the Start button.
Click it to open. Right-click it for \"Start with Windows\"."
fi
if [ -n "$helper" ] && [ -n "$came_from" ]; then
  echo "
Browser button: it has a new name, too. If you use it, remove \"$came_from Link\" in
your browser and add the new one:   bash install-browser-addon.sh"
elif [ -n "$helper" ]; then
  echo "
Browser button: the VGrab Link button works from now on if it is already in your
browser. To add it:   bash install-browser-addon.sh"
fi
echo "
Next time, to update: leave the new zip in Downloads, do not extract it, and in
$(cygpath -w "$dir") run:   bash update.sh"
