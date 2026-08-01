# Customizing the Page

Everything you'll want to change is in `index.html`.

## Audio files

Put your tracks next to `index.html`, named `processional.mp4` and `anthem.mp4`
by default. To use different names or formats, edit the `data-file` attribute on
each clip section:

```html
<section class="clip" data-file="processional.mp4" data-type="audio/mp4">
```

**Add or remove tracks** by copying or deleting a whole `<section class="clip">`
block. The page adapts automatically — the "ready" banner waits for however many
tracks are present.

### Format

Use **`.mp4` / AAC** for universal playback — it works on iPhone/iPad Safari,
Chrome, Firefox, and Android. WebM/Opus works everywhere *except* older Safari,
so if you offer it, list an `.mp4` source too. Convert with:

```bash
ffmpeg -i input.webm -c:a aac -b:a 192k output.mp4
```

Keep tracks short-ish — they load fully into memory, which is fine for a few
minutes of audio but not for hour-long files.

## Labels

Edit the `<h2>` (section title) and the `<p class="sub">` line beneath it:

```html
<h2>Processional</h2>
<p class="sub">Artist — Title</p>
```

## Logo

Replace the `YOUR LOGO` placeholder in the header with your own:

```html
<img class="logo" src="logo.png" alt="Your event">
```

Inline it as a `data:` URI instead of a file if you need it to appear **offline**
(the same trick the favicon uses), so the tab and header don't break once the
device drops its connection.

## Colours

Edit the CSS variables in the `:root` block near the top:

```css
--bg:     #000000;   /* page background      */
--accent: #F0D800;   /* progress + ready state */
--ink:    #183090;   /* headings on the cards */
```

## Favicon (tab icon)

Replace the inline SVG in `<link rel="icon" ...>` with your own icon — a `data:`
URI keeps it working offline. Small marks read better than full logos at 16px.

Next: **[[Running at an Event|Running-at-an-Event]]**
