# LocalCoinSwap Profile Prototype

A tiny Windows tool that opens a LocalCoinSwap profile page in its own browser
window with the displayed name changed to whatever you want (default:
**"My Profile"**). The change stays put when you refresh.

Great for **screenshots, mockups, and screen-recorded demos**.

> [!IMPORTANT]
> This changes what **you** see, in **this one browser window, on your computer only**.
> - It does **not** change the real localcoinswap.com website.
> - Anyone else who opens the link still sees the real, unchanged page.
> - Nothing is saved to the website or visible to other people.
>
> It's a local visual prototype — nothing more.

## Requirements

- Windows
- Google Chrome (or Microsoft Edge)

## How to use

1. Download this repo (green **Code** button → **Download ZIP**) and unzip it, or `git clone` it.
2. Double-click **`Launch-Prototype.bat`**.
3. A browser window opens showing the profile as **"My Profile"**. Refresh all you like — it stays.

If Windows shows a blue *"Windows protected your PC"* box, click **More info → Run anyway** (that warning appears for any `.bat` file).

To close the demo, close that browser window. To reopen, run `Launch-Prototype.bat` again.

## Change the text or target profile

Open **`injector.ps1`** and edit the three lines at the top:

```powershell
$URL = 'https://localcoinswap.com/profile/LavenderDuckc80f'   # profile page to open
$OLD = 'LavenderDuckc80f'   # the real text on that page
$NEW = 'My Profile'         # what you want it to say
```

Save, then run `Launch-Prototype.bat` again.

## How it works

The launcher opens Chrome/Edge with a debugging port and a blank page. A small
PowerShell helper (`injector.ps1`) connects to that port, arms a network-level
override that rewrites the page's HTML **before it renders**, then navigates to
the profile — so the new text appears instantly with no flicker, and again on
every refresh. The helper runs hidden and stops when you close the window.

## Files

| File | What it is |
|------|------------|
| `Launch-Prototype.bat` | Double-click to run. Finds Chrome/Edge, opens the debug browser, starts the helper. |
| `injector.ps1` | The helper that rewrites the page. Holds the `$URL/$OLD/$NEW` settings. |
| `README.txt` | Plain-text version of these instructions. |
