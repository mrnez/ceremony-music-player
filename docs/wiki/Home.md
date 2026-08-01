# Ceremony Music Player

A tiny, dependency-free web page for playing a short set of audio tracks at a
live event — medal ceremonies, graduations, assemblies — from a phone, tablet,
or laptop, **reliably, even with no network during the event**.

It downloads each track fully into the browser *before* the ceremony, then
plays entirely from memory. Once loaded, the device can lose all connectivity —
or be put in Airplane Mode on purpose — and playback still works.

## Start here

- **[[Setup with nginx|Setup-with-nginx]]** or **[[Setup with Apache|Setup-with-Apache]]** — get it hosted and password-protected
- **[[Customizing the Page|Customizing-the-Page]]** — your tracks, labels, logo, and colours
- **[[Running at an Event|Running-at-an-Event]]** — the run-of-show for whoever plays the music
- **[[Troubleshooting]]** — the things that actually go wrong on the day

## How it works

- A single static `index.html`. No server-side code, no build step, no framework.
- On load it fetches each audio file completely into memory (a Blob), shows a
  per-track progress bar, and only enables playback once a track is fully
  cached. A banner turns "ready" when **all** tracks are loaded.
- Because the audio lives in the browser, the host can switch to **Airplane
  Mode** (stopping calls and notifications) and re-enable just Bluetooth —
  playback continues with zero network.
- The favicon and theme are inlined, so even the browser-tab icon works offline.
- Access is gated by **HTTP Basic Auth** at the web-server level, so visitors
  get a password prompt before the page or the audio can be reached.

## What's in the repo

| File | Purpose |
|------|---------|
| `index.html` | The player page — edit track filenames, labels, logo, and colours here. |
| `deploy.sh` | Optional one-shot nginx setup for Debian/Ubuntu. |
| `LICENSE` | MIT. |
| `.gitignore` | Keeps audio files out of the repo — **don't commit copyrighted tracks.** |

There are intentionally **no audio files** in the repo. You supply your own and
place them next to `index.html` on the server.
