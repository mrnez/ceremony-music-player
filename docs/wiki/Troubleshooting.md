# Troubleshooting

## At the event

**The "ready" banner never appears.**
Weak signal — the tracks haven't finished downloading. Move to better coverage
and let both progress bars complete. Don't switch to Airplane Mode until it's
ready.

**No sound, or the sound comes from the phone instead of the speaker.**
Check the phone's audio output is set to the Bluetooth speaker. On iPhone, open
Control Centre, tap the audio icon, and pick the speaker. Confirm the phone's
media volume is up and the speaker isn't turned down.

**Playback stopped part way through.**
Usually a call or notification. Airplane Mode prevents this — see
**[[Running at an Event|Running-at-an-Event]]**. Tap play again to resume.

**The page asks for the password again.**
The browser tab was closed. Turn data back on, reopen the page, log in, and wait
for the ready banner again.

**A track won't play on an iPhone.**
The file is probably WebM/Opus, which older Safari can't play. Provide an
`.mp4` / AAC version — see **[[Customizing the Page|Customizing-the-Page]]**.

## Hosting

**Password prompt never appears / anyone can reach the files.**
The `auth_basic` (nginx) or `AuthType Basic` (Apache) block isn't applied to the
directory being served. Re-check the site config points at the same web root as
your files, and that you reloaded the server.

**403 Forbidden.**
File permissions. Make sure the web root is readable by the server user:
`sudo chown -R www-data:www-data /var/www/ceremony`.

**Site unreachable from outside.**
Port 80 (or 443) isn't open in the firewall / cloud console. That's separate
from the web server itself.

**certbot fails.**
Usually DNS or ports: the domain must resolve to this server's IP, and ports 80
and 443 must be reachable. Confirm with `dig +short your.domain` before running
certbot.

**The favicon still shows the old icon after an update.**
Browsers cache favicons aggressively. Hard-refresh, or close and reopen the tab.

Still stuck? Open an issue on the repository.
