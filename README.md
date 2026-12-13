# WIT Calendar for TRMNL

A [TRMNL](https://trmnl.com) plugin that shows the class day of a Wentworth Institute of Technology student. The data comes from [WIT Calendar](https://calendar.witcc.dev).

![The full layout during a class](screenshots/now_next-full.png)

## What it shows

The server sets a `mode`, and the screen follows it:

| Mode | When | The screen shows |
| --- | --- | --- |
| `now_next` | Until the last class of the day ends | The class now and the next class |
| `tomorrow` | After the last class | The first class tomorrow |
| `no_class` | Weekends, holidays, study days and finals | "No classes" and the reason |

The full and half vertical layouts also show the next final exams. The title bar shows the week of the term. The plugin has the full, half horizontal, half vertical and quadrant layouts, in landscape and portrait.

On a color screen, such as a black, white, red and yellow (B/W/R/Y) panel, the plugin adds color:

- The top label of each screen (such as "NOW · ENDS 11:15 AM" or "TOMORROW · TUESDAY, DEC 8") has a yellow background.
- The "Today" and "Finals" headings are red.
- The current class in the Today list is red.
- The day count of a final exam that is 0 to 3 days away is red.

On a grayscale screen (1-bit, 2-bit or 4-bit), these items stay black and white. A screen with red but no yellow ink prints the yellow as its nearest ink. A screen with yellow but no red ink can print the red text as yellow, which is hard to read on white.

![The full layout on a B/W/R/Y screen](screenshots/now_next-full-bwry.png)

## Set it up

1. Sign in to [calendar.witcc.dev](https://calendar.witcc.dev) with your WIT account.
2. Open Settings, then Display tokens, and make a token.
3. Install the plugin on TRMNL and paste the token in the **Display token** field.

The token can read your classes, final exams and term dates only. It cannot change data. Revoke it on the same page when you stop using the display. With no token, the plugin shows demo data.

## How it works

TRMNL polls `GET https://calendar.witcc.dev/display/today` with the header `Authorization: Bearer <token>`. The server sends every time as a label in Eastern Time, so the markup does no date math. The feed is documented in [docs/display-feed.md](https://github.com/WITCodingClub/calendar-backend/blob/main/docs/display-feed.md) of the WIT Calendar backend.

```mermaid
flowchart LR
  T[TRMNL server] -- "GET /display/today<br>Bearer token" --> W[WIT Calendar]
  W -- JSON with mode --> T
  T -- rendered screen --> D[TRMNL device]
```

## Files

| Path | Contents |
| --- | --- |
| `src/settings.yml` | The polling settings and the form fields, in the TRMNL export format |
| `src/shared.liquid` | Templates that every layout uses |
| `src/full.liquid`, `src/half_horizontal.liquid`, `src/half_vertical.liquid`, `src/quadrant.liquid` | One file for each layout |
| `fixtures/` | Sample answers from the feed, one for each mode |
| `scripts/render.rb` | Renders each layout with each fixture to `tmp/` for a check in a browser |
| `screenshots/` | Renders of each mode and layout at 800 by 480: 2-bit landscape, 2-bit portrait (`-portrait`) and B/W/R/Y color (`-bwry`) |

## Change the markup

1. Edit the files in `src/`.
2. Install the Liquid gem with `gem install liquid`. Then run `ruby scripts/render.rb` and open the files in `tmp/` in a browser at 800 by 480, or at 480 by 800 for the `-portrait` files. The `-1bit`, `-4bit` and `-bwry` files use the 1-bit, 4-bit and B/W/R/Y screens.
3. Copy the changed files to the plugin on TRMNL, or import `src/` as a ZIP file.

The render script is an approximation of the TRMNL renderer. Check the result in the TRMNL preview before you publish.
