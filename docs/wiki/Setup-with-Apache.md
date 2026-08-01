# Setup with Apache

On Debian/Ubuntu. Put `index.html` **and your audio files together** in one web
root, e.g. `/var/www/ceremony/`.

## 1. Install Apache and the password tool

```bash
sudo apt install -y apache2 apache2-utils
```

## 2. Put your files in place

```bash
sudo mkdir -p /var/www/ceremony
sudo cp index.html processional.mp4 anthem.mp4 /var/www/ceremony/
sudo chown -R www-data:www-data /var/www/ceremony
```

## 3. Create the password (Basic Auth)

```bash
sudo htpasswd -c /etc/apache2/.ceremony_htpasswd host
```

> `-c` **creates or overwrites** the file. Omit it to add more users.

## 4. Virtual host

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

## 5. Enable and reload

```bash
sudo a2ensite ceremony
sudo a2dissite 000-default        # optional
sudo apache2ctl configtest && sudo systemctl reload apache2
```

## Shared hosting (no vhost access)

Drop a `.htaccess` in the web root instead (needs `AllowOverride AuthConfig`):

```apache
AuthType Basic
AuthName "Ceremony Access"
AuthUserFile /full/path/to/.htpasswd
Require valid-user
```

## Open the firewall

Allow port **80** (and **443** for HTTPS) in your firewall or cloud console.

## HTTPS (recommended)

Basic Auth over plain HTTP sends the password in cleartext. With a domain
pointed at the server:

```bash
sudo apt install -y certbot python3-certbot-apache
sudo certbot --apache -d ceremony.example.org --redirect
```

Next: **[[Customizing the Page|Customizing-the-Page]]** ·
**[[Running at an Event|Running-at-an-Event]]**
