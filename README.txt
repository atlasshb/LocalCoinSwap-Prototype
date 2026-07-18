LocalCoinSwap Profile Prototype
================================

WHAT THIS IS
------------
A tiny tool that opens a LocalCoinSwap profile page in its own browser window
with the displayed name changed to whatever you want (default: "My Profile").
The change stays put when you refresh the page.

Great for: screenshots, mockups, screen-recorded demos.


IMPORTANT - READ THIS
---------------------
This changes what YOU see, in THIS one browser window, on YOUR computer only.
- It does NOT change the real localcoinswap.com website.
- Anyone else who opens the link still sees the real, unchanged page.
- Nothing you do here is saved to the website or visible to other people.
It's a local visual prototype, nothing more.


REQUIREMENTS
------------
- Windows
- Google Chrome (or Microsoft Edge) installed


HOW TO USE IT
-------------
1. Unzip this folder anywhere (Desktop is fine).
2. Double-click  Launch-Prototype.bat
3. A browser window opens showing the profile with the name "My Profile".
   Refresh all you like - it stays.

(If Windows shows a blue "Windows protected your PC" box, click
 "More info" -> "Run anyway". That warning appears for any .bat file.)

To close the demo, just close that browser window.
To reopen it later, double-click Launch-Prototype.bat again.


CHANGE THE TEXT
---------------
Open  injector.ps1  in Notepad and edit this line near the top:

    $NEW = 'My Profile'

Put whatever you want between the quotes, save, then run Launch-Prototype.bat
again.


USE A DIFFERENT PROFILE
-----------------------
1. In Launch-Prototype.bat, change the web address at the bottom to the
   profile you want (e.g. .../profile/SomeOtherUser).
2. In injector.ps1, set  $OLD = 'SomeOtherUser'  (the profile's real name,
   exactly as it appears on the page).
3. Set  $NEW  to what you want it to say.
4. Run Launch-Prototype.bat.


HOW IT WORKS (for the curious)
------------------------------
The launcher opens Chrome/Edge with a debugging port enabled. A small
PowerShell helper (injector.ps1) connects to that port and rewrites the page's
HTML on the way in - before the page is drawn - so the new text appears
instantly with no flicker, and again on every refresh. The helper runs hidden
and stops when you close the browser window.


TROUBLESHOOTING
---------------
- "Nothing changed": make sure only ONE copy is running, then close the window
  and relaunch with Launch-Prototype.bat.
- "Could not find Chrome or Edge": install Google Chrome and try again.
- Antivirus flags the .bat/.ps1: they're plain text - you can open both in
  Notepad and read exactly what they do.
