# Daily Briefing

A one-screen morning briefing page for Windows. It is laid out for a 1920×1080 monitor and loads fresh data every time it opens.

- **Weather** for Bloomington, Indiana: current conditions, 7-day forecast and National Weather Service alerts (Open-Meteo, NWS)
- **Bloomington news** (B Square Bulletin + Google News)
- **Toronto Maple Leafs**: record, streak, last and next game
- **NHL scores and news**, with Leafs games and stories first (ESPN)
- **PWHL scores and news** (PWHL/HockeyTech feed + Google News)
- **Canada news** (CBC)
- **Game deep dive**: click any Leafs, NHL or PWHL game to see the box score, scoring, penalties, team stats, a shot map (NHL only) and player and goalie lines. Upcoming NHL games show the matchup, betting line and injuries.
- **Sports tab**: Leafs schedule with US and Canadian TV, Leafs scoring leaders and goalies, Atlantic Division standings, a Toronto Sceptres spotlight, PWHL standings, and IU Hoosiers football and men's and women's basketball (record, ranking, last and next game)
- **Toronto Sceptres** games and stories are highlighted throughout, like the Leafs
- **Weather detail**: click the weather card for a 24-hour forecast, the Indianapolis radar loop and full weather alerts
- **USD ↔ CAD** exchange rate with a 30-day trend in the header
- **Goal alerts**: turn on with the 🔔 button; while the page is open, the Leafs scoring plays a horn and shows a Windows notification
- **Auto-refresh** every 15 minutes while the page is open
- **Your calendar** (optional): today's events at the top of the left column; see below

## Files

| File | What it does |
| --- | --- |
| `index.html` | The briefing page |
| `server.ps1` | Small local helper on `http://localhost:8765/` that serves the page and fetches news feeds, photos and scores that browsers can't load directly |
| `Open Daily Briefing.bat` | Starts the helper and opens the page |
| `Set up auto-start.bat` | One-time setup on a new PC: starts the helper at Windows sign-in |

## Setup on a new Windows PC

1. Download or clone this repository into any folder.
2. Double-click **`Set up auto-start.bat`** once.
3. Bookmark **http://localhost:8765/**.

You don't need to install anything; it uses the PowerShell that comes with Windows. If Windows warns about a downloaded `.bat` file, choose **More info → Run anyway**, or right-click the file → Properties → **Unblock**.

If you move the folder, run `Set up auto-start.bat` again.

## Adding your calendar (optional)

1. Get your calendar's private **ICS** link:
   - **Outlook / Microsoft 365** (for example IU): open Outlook on the web → Settings → Calendar → Shared calendars → *Publish a calendar* → choose your calendar and *Can view all details* → Publish → copy the **ICS** link.
   - **Google Calendar**: Settings → your calendar → *Integrate calendar* → copy the **Secret address in iCal format**.
2. Create a file named `calendar.txt` in this folder and paste the link into it. Put each link on its own line if you have more than one.
3. Refresh the page. A **Today** card appears above Bloomington news.

`calendar.txt` is listed in `.gitignore`, so your private link never gets uploaded to GitHub. Anyone with that link can see your calendar, so don't share it.
