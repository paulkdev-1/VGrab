<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="vgrab-logo-dark.webp"><img src="vgrab-logo.webp" alt="VGrab, video source extractor" width="520"></picture></p>

# VGrab

VGrab finds the real video behind a web page and saves it as one file. It lives as a small button on the Windows 11 taskbar. Click the button, paste a page address, pick a quality, download.

**No account. No login. No payment.** VGrab was made because so many video download tools now want you to sign up or pay. This one doesn't.

It is free to use. It is not open source: see [the licence](#licence).

> [!CAUTION]
> ## Windows Defender will probably warn you about VGrab
>
> **It may block VGrab and call it a trojan.** It did that with an earlier version, under the name `Trojan:Win32/Bearfoos.A!ml`. VGrab is new and is not signed with a certificate that Windows recognises. We believe the warning is a mistake, but that is not proven.
>
> **If Defender blocks it, VGrab does not run until you allow it yourself:** [follow these steps](#if-windows-security-blocks-vgrab).
>
> **Not sure, or do not trust it? Do not allow it.** Scan the zip first, for example at [VirusTotal](https://www.virustotal.com), which checks a file with many antivirus programs at once. Then decide for yourself.
>
> Only download VGrab from this GitHub: <https://github.com/paulkdev-1>

Make sure you have permission before you download or copy a video that is
protected by copyright or licensed. VGrab may not be used for criminal
activity. We are not responsible for misuse. The same agreement is in the
program, behind the page button at the top of the window.

## How to use it

<img src="diagrams/how-to-use.svg" alt="Share the page, Find, pick a quality, start, and the file is in your folder" width="620">

## Adverts during a recording

<img src="diagrams/advert-timeline.svg" alt="The page shows adverts between the parts of a video. Your file holds only the parts, joined" width="620">

## What VGrab does while it records

<img src="diagrams/while-it-records.svg" alt="It records only while your video is moving, waits during adverts for up to five minutes each time, and joins the parts. If the video does not come back, it saves the part so far" width="620">

## What it does

- **Finds the video.** Give it the address of a page. It reads the page, follows the players embedded in it and lists every video it finds, with the real link for each.
- **Digs deeper when needed.** If the regular search finds nothing, it asks whether to investigate: a hidden browser loads the page, presses play and notes which video the page asks for.
- **Records when there is nothing to download.** Some sites, YouTube among them, give out no address for their video. VGrab then plays the video in a hidden browser with the sound off and keeps exactly what the site's own player receives. It runs out of sight and names the file after the video. On some sites this is quicker than watching; on others it takes as long as the video and its adverts. One recording runs at a time.
- **Changed your mind?** While VGrab searches, or shows what it found, the Find button is a Cancel button. It stops the search and clears the screen. Downloads and recordings go on.
- **Recording is always on offer.** If what VGrab found is the wrong video, or only comes in a low quality, press Record instead at the bottom of Find. It then shows the qualities the page itself has.
- **Leaves the adverts out.** While a site shows an advert, the recording waits. It goes on from the same second when the video is back. An advert that is part of the video itself stays in. Known problem: on some sites the sound can drop out after such a stop, until the next part starts.
- **Keeps what it has.** If a recording stops on the way, the part so far is saved as a file you can play, with the time it stopped at in its name.
- **Asks which quality to record.** When a site's player offers several, VGrab shows them right where it found the video. You click one and press Start recording, and only then does it go to Downloads. Nothing is recorded before that. It checks that the page really switched, and shows the quality while it records. If the site keeps one for paying members, it says so and offers the next one.
- **Keeps the list tidy.** Clear takes finished downloads off the list, and they leave by themselves after 24 hours. The videos stay in your folder.
- **You choose the steps.** Regular search, deep investigation and recording can each be switched off, or recording can be made the first thing Find does.
- **Lets you choose.** Video with audio, video only or audio only. Every quality the site offers, from 480p to 4K, and every sound track.
- **Downloads properly.** Several connections at once, pause and resume, retries, a speed limit, a queue. Picture and sound that arrive separately are joined into one MP4.
- **Stays out of the way.** With the window closed and nothing downloading, only the taskbar button is running.
- **Goes where you want it.** Drag the button to any free part of the taskbar. It remembers the place.
- **Learns your choices.** A very small helper model (about 31 KB) learns when you pick a different link than the one put first, and gets it right next time on that site.
- **Optional browser add-on.** Click the "VGrab Link" button in your browser and VGrab opens and looks for the video on that page. Only the page you click on is sent, and only to VGrab on your own PC.

## What it does not do

- **It does not break copy protection.** Video protected with Widevine, PlayReady or FairPlay (paid streaming services, and some videos on other sites) is recognised and refused.
- **It does not work on every site.** No program does. See the list below.
- **It does not record live broadcasts**, and it does not record copy-protected video either.

## Tried on real sites (26 to 28 December 2026)

| Site | Result |
| --- | --- |
| Internet Archive, W3Schools, Wikimedia Commons, TED, Streamable | Found and downloaded |
| Test streams (HLS and DASH) | Downloaded, joined, play through |
| hls.js demo page | Found by the deep investigation; also recorded whole |
| YouTube (three openly licensed videos, up to 720p) | Recorded whole |
| Vimeo (one public video) | Refused: that video is copy-protected |
| Dailymotion (three videos) | Recorded whole; adverts before the video are waited out |
| X (two posts) | Recorded whole |
| NASA+ (one video) | Recorded whole; the picture size changes after the first seconds |

YouTube can change how it sends video at any time; recording there then stops working until VGrab is updated.

Sites change. A site that works today may not work next month, and the other way round.

## Requirements

- Windows 11. (Linux is planned. Mac is not decided.)
- [ffmpeg](https://ffmpeg.org) to join picture and sound. Put `ffmpeg.exe` in the VGrab folder.
- [Git Bash](https://git-scm.com/download/win) to run the install script.

## Install

**Read the red warning at the top of this page first.**

1. Download the zip from the Releases page and extract all of it.
2. Open the folder `VGrab` it makes and copy `ffmpeg.exe` into it.
3. In Git Bash, in that folder: `bash install.sh`. It asks whether you want a shortcut on your desktop, which opens VGrab again after you quit it.

VGrab is installed for you only, in `C:\Users\<you>\Apps\VGrab`, with no administrator rights. Its button appears on the taskbar, left of the Start button. Right-click the button for "Start with Windows".

For the browser add-on, afterwards: `bash install-browser-addon.sh`. It asks which browser you use, then prints the three steps for it. Browsers do not let a script add an add-on for you.

Afterwards, switch these on, because they are usually off:

- **Firefox**: Extensions and themes > Extensions > the three dots next to VGrab Link > **Manage**. Set **Run in Private Windows** and, if it is listed, **Run on sites with restrictions** to **Allow**.
- **Chrome and Edge**: on the extensions page, open **Details** for VGrab Link and switch on **Allow in Incognito** (Edge: **Allow in InPrivate**).

To remove VGrab: `bash uninstall.sh`. It removes the program, its settings and its start-up entry. It never touches the videos you downloaded.

If VGrab says it cannot reach the internet, check that your firewall or security program is not blocking `vgrab-app.exe`.

### Update

1. Download the new zip and leave it in Downloads. You do not need to extract it.
2. Open `C:\Users\<you>\Apps\VGrab`, right-click an empty spot, choose **Open Git Bash here** and run `bash update.sh`.

It finds the newest zip, replaces the program's files in that same folder and starts VGrab again. Your settings, download list, `ffmpeg.exe` and videos stay. The first line of `READ ME.txt` says which version you have. Running `bash install.sh` from a newer zip works too: it sees that VGrab is there and asks whether to update it. If you say no, it asks whether to erase your settings and download list and install it as new. Your videos stay.

For a zip somewhere else: `bash update.sh "D:\Folder\VGrab-1.2.3-windows.zip"`.

### Coming from VTrace

VGrab was called VTrace up to 0.10.23. Extract the VGrab zip once and run `bash install.sh` in the folder it makes. It copies your settings, download list and `ffmpeg.exe`, then asks whether to remove the old VTrace. Three things are up to you:

- **Browser button:** remove "VTrace Link" in your browser and add the new one with `bash install-browser-addon.sh`.
- **Firewall:** allow `vgrab-app.exe` and `vgrab.exe` if yours asks for each program.
- **Windows Security:** if you had to allow VTrace there, Windows sees VGrab as a new program. Remove the old exception, and only add a new one if VGrab is blocked.

### If Windows Security blocks VGrab

VGrab is new and not signed, so Windows Security can take it for something harmful by mistake. Only allow it if you downloaded VGrab from this GitHub: <https://github.com/paulkdev-1>. If you got it anywhere else, or are not sure, leave it blocked.

**Try this first**, in Windows Security > Virus & threat protection:

1. **Protection history**: open the entry for `vgrab-app.exe`, then **Actions > Restore**.
2. **Manage settings > Add or remove exclusions > Add an exclusion > File**. Pick `vgrab-app.exe` in the folder it was restored to.
3. Run `bash install.sh` again, or click the VGrab button if it was already installed. If Windows then blocks the installed copy, do the same for `C:\Users\<you>\Apps\VGrab\vgrab-app.exe`.

**Only if that does not work**, tell Windows not to scan VGrab's folder:

1. Make the folder `C:\Users\<you>\Apps\VGrab` if it is not there yet.
2. In the same place, choose **Folder** instead of File, and pick that folder.
3. Make a folder named `setup` inside it, extract the whole zip there, and run `bash install.sh` from there. You can delete `setup` afterwards.

Do not choose File type or Process. Windows no longer checks what you exclude, so do not save downloads in that folder.

## Your responsibility

Whether you may keep a copy of a video depends on the terms of the site it comes from and on the copyright of the video. That is for you to check.

## Bugs

Please report them on the Issues page: the address of the page, what you expected and what happened.

## Licence

VGrab is free to use. You may not change it, sell it, or copy and redistribute it or its code. It comes with no warranty, and the author is not liable for any problem arising from its use. The full text is in `LICENSE.txt`. Work by others that VGrab includes is listed in `OTHER LICENSES.txt`.
