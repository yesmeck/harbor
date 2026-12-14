# harbor

The landing page and releases of Harbor, a native Docker app for macOS and Linux.

Plain HTML and CSS, no build step: `index.html`, `style.css` and the app icon (copied from the Harbor repo's
`assets/`). Open `index.html` in a browser to preview it.

Every push to `main` deploys the site to GitHub Pages (`.github/workflows/pages.yml`):
https://yesmeck.github.io/harbor/

The page's text follows Harbor's README. Harbor's source is private; its release workflow publishes every release
(the downloads, and the `latest.json` and OTA packages installed apps update from) to this repository, and download
links point at the latest one: https://github.com/yesmeck/harbor/releases/latest
