# Ceremony Music Player

A tiny, dependency-free web page for playing a short set of audio tracks at a
live event — medal ceremonies, graduations, assemblies — from a phone, tablet,
or laptop, **reliably, even with no network during the event**.

It was originally built for medal ceremonies at a multi-sport Games, where a
host plays a processional and an anthem from their own phone over Bluetooth to
a PA system, often on flaky venue Wi-Fi or cellular. It's deliberately generic
so anyone can reuse it.

## Why it exists

Streaming audio live during a ceremony is risky: a dropped signal at the wrong
moment is very visible and very awkward. This page takes the opposite approach —
it **downloads each track completely into the browser before the ceremony
starts**, then plays entirely from memory. Once the tracks are loaded, the
device can lose all connectivity (or be put in Airplane Mode on purpose) and
playback still works.

## How it works

- A single static `index.html`. No server-side code, no build step, no
  framework, no dependencies.
- On load, the page `fetch()`es each audio file fully into memory (a Blob),
  shows a per-track progress bar, and only reveals the play controls once a
  track is completely cached. A banner turns "ready" when **all** tracks are
  loaded.
- Because the audio lives in the browser, the host can switch the phone to
  **Airplane Mode** — which stops calls and notifications from interrupting the
  music — and re-enable just Bluetooth. Playback continues with zero network.
- The favicon and theme are inlined, so even the browser-tab icon works
  offline.
- Access is gated by **HTTP Basic Auth** at the web-server level (nginx or
  Apache), so visitors get a password prompt before the page or the audio can
  be reached.

At the event: open the page → log in → wait for the "ready" banner → connect
Bluetooth → (optionally) go Airplane Mode and re-enable Bluetooth → tap play on
each track when cued. **Don't reload the page once you're offline.**

## What's in this repo

| File | Purpose |
|------|---------|
| `index.html` | The player page. Edit track filenames, labels, logo, and colours here. |
| `deploy.sh` | Optional one-shot nginx setup for Debian/Ubuntu. |
| `LICENSE` | MIT. |
| `.gitignore` | Keeps audio files out of the repo — **don't commit copyrighted tracks.** |

There are intentionally **no audio files** in this repo. You supply your own
and place them next to `index.html` on the server (see below).

## Customising the page

Everything you'll want to change is near the top of `index.html`:

1. **Audio files** — put your tracks next to `index.html`, named
   `processional.mp4` and `anthem.mp4` by default. To use different names or
   formats, edit the `data-file` attribute on each
   `<section class="clip" data-file="...">`. Add or remove `clip` sections to
   change the number of tracks.
2. **Labels** — edit the `<h2>` (section title, e.g. "Processional") and the
   `<p class="sub">` line (shown as `Artist — Title`).
3. **Logo** — replace the `YOUR LOGO` placeholder in the header with
   `<img class="logo" src="logo.png" alt="Your event">`. Inline it as a
   `data:` URI if you need it to display offline.
4. **Colours** — edit the `--bg`, `--accent`, and `--ink` CSS variables in the
   `:root` block.
5. **Favicon** — replace the inline SVG in `<link rel="icon" ...>`.

### Audio format note

Use `.mp4` / AAC for universal playback — it works on iPhone/iPad Safari,
Chrome, Firefox, and Android. WebM/Opus works everywhere **except** older
Safari, so if you offer it, list an `.mp4` source too. To convert:

```bash
ffmpeg -i input.webm -c:a aac -b:a 192k output.mp4
```

Keep tracks reasonably short — they're loaded fully into memory, which is fine
for a few minutes of audio but not for hour-long files.

## Hosting

### Where the files go

Put `index.html` **and your audio files together** in one web-root directory,
for example `/var/www/ceremony/`:

```
/var/www/ceremony/
├── index.html
├── processional.mp4
└── anthem.mp4
```

### Option A — nginx

```bash
# 1. Install nginx and the password tool
sudo apt install -y nginx apache2-utils

# 2. Put your files in place
sudo mkdir -p /var/www/ceremony
sudo cp index.html processional.mp4 anthem.mp4 /var/www/ceremony/
sudo chown -R www-data:www-data /var/www/ceremony

# 3. Create the password (username "host"; you'll be prompted for the password)
sudo htpasswd -c /etc/nginx/.ceremony_htpasswd host
```

Create `/etc/nginx/sites-available/ceremony`:

```nginx
server {
    listen 80;
    server_name _;                 # or your domain

    root /var/www/ceremony;
    index index.html;

    auth_basic "Ceremony Access";
    auth_basic_user_file /etc/nginx/.ceremony_htpasswd;

    location / { try_files $uri $uri/ =404; }
}
```

Enable it and reload:

```bash
sudo ln -s /etc/nginx/sites-available/ceremony /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx
```

(Or just run `sudo bash deploy.sh`, which does all of the above.)

### Option B — Apache

```bash
# 1. Install Apache and the password tool
sudo apt install -y apache2 apache2-utils

# 2. Put your files in place
sudo mkdir -p /var/www/ceremony
sudo cp index.html processional.mp4 anthem.mp4 /var/www/ceremony/
sudo chown -R www-data:www-data /var/www/ceremony

# 3. Create the password
sudo htpasswd -c /etc/apache2/.ceremony_htpasswd host
```

Create `/etc/apache2/sites-available/ceremony.conf`:

```apache
<VirtualHost *:80>
    DocumentRoot /var/www/ceremony

    <Directory /var/www/ceremony>
        AuthType Basic
        AuthName "Ceremony Access"
        AuthUserFile /etc/apache2/.ceremony_htpasswd
        Require valid-user
        Options -Indexes
        AllowOverride None
    </Directory>
</VirtualHost>
```

Enable it and reload:

```bash
sudo a2ensite ceremony
sudo a2dissite 000-default        # optional
sudo apache2ctl configtest && sudo systemctl reload apache2
```

On shared hosting where you can't edit a vhost, drop a `.htaccess` in the web
root instead (requires `AllowOverride AuthConfig`):

```apache
AuthType Basic
AuthName "Ceremony Access"
AuthUserFile /full/path/to/.htpasswd
Require valid-user
```

### Basic Auth notes

- The password prompt is the browser's native dialog. The session lasts until
  the browser tab is closed.
- Add another user with `htpasswd /etc/nginx/.ceremony_htpasswd anotheruser`
  (omit `-c`, which **creates/overwrites** the file).

### HTTPS (recommended)

Basic Auth over plain HTTP sends the password in cleartext. If hosts log in
over public Wi-Fi or cellular, add TLS. With a domain pointed at the server:

```bash
# nginx
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d ceremony.example.org --redirect

# Apache
sudo apt install -y certbot python3-certbot-apache
sudo certbot --apache -d ceremony.example.org --redirect
```

## Running it at an event

1. Open the page and log in **while you still have a signal**.
2. Wait for the banner to show that all tracks are loaded.
3. Connect your Bluetooth speaker / PA.
4. *(Optional but recommended)* switch the phone to Airplane Mode, then
   re-enable Bluetooth. This prevents calls and notifications from interrupting
   playback.
5. Tap play on each track when cued. **Do not reload the page once offline.**

## License

MIT — see [LICENSE](LICENSE). Originally built for BC Summer Games medal
ceremonies; freely reusable. Please don't commit copyrighted audio to your
fork.
