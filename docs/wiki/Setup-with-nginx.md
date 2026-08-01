# Setup with nginx

On Debian/Ubuntu. Put `index.html` **and your audio files together** in one web
root, e.g. `/var/www/ceremony/`.

## 1. Install nginx and the password tool

```bash
sudo apt install -y nginx apache2-utils
```

## 2. Put your files in place

```bash
sudo mkdir -p /var/www/ceremony
sudo cp index.html processional.mp4 anthem.mp4 /var/www/ceremony/
sudo chown -R www-data:www-data /var/www/ceremony
```

```
/var/www/ceremony/
├── index.html
├── processional.mp4
└── anthem.mp4
```

## 3. Create the password (Basic Auth)

Username `host`; you'll be prompted for the password:

```bash
sudo htpasswd -c /etc/nginx/.ceremony_htpasswd host
```

> `-c` **creates or overwrites** the file. To add a second user later, run the
> same command **without** `-c`.

## 4. Site config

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

## 5. Enable and reload

```bash
sudo ln -s /etc/nginx/sites-available/ceremony /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx
```

Visit the server; you'll get a password prompt, then the player.

> **Shortcut:** with `index.html` and your audio next to `deploy.sh`, running
> `sudo bash deploy.sh` does all of the above (and can request a certificate).

## 6. Open the firewall

Allow port **80** (and **443** for HTTPS) in your firewall or cloud console —
this is separate from the OS and easy to forget.

## HTTPS (recommended)

Basic Auth over plain HTTP sends the password in cleartext. If people log in
over public Wi-Fi or cellular, add TLS. With a domain pointed at the server:

```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d ceremony.example.org --redirect
```

Next: **[[Customizing the Page|Customizing-the-Page]]** ·
**[[Running at an Event|Running-at-an-Event]]**
