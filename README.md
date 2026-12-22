# harbor

The landing page and releases of Harbor, a native Docker app for macOS and Linux.

Plain HTML and CSS, no build step: `index.html`, `style.css` and the app icon (copied from the Harbor repo's
`assets/`). Open `index.html` in a browser to preview it.

Every push to `main` deploys the site to GitHub Pages (`.github/workflows/pages.yml`):
https://yesmeck.github.io/harbor/

Linux defaults to `curl -fsSL https://yesmeck.github.io/harbor/install.sh | sh`.
Keep `install.sh` and the Linux command/inspect link when editing or regenerating this page.
The installer requires Python 3.9+, resolves the latest official Linux x86_64 tarball via
GitHub, and verifies the release asset SHA-256 before extraction. Missing digests fail closed.
It preserves the writable executable/nsh layout under `~/.local/opt/harbor`, creates
`~/.local/bin/harbor` and XDG desktop/icon entries, and refuses unmarked existing installs.
Close Harbor before reinstalling. Installation replacement rolls back on errors; an interrupted
process may leave `.harbor-install.lock` in `~/.local/opt` (remove only after confirming no
installer is running). AppImage/deb and macOS downloads remain available.
The public static files are the website source of truth; the private app release workflow
publishes release assets, not these files. Never push private repository history here.

The page's text follows Harbor's README. Harbor's source is private; its release workflow publishes every release
(the downloads, and the `latest.json` and OTA packages installed apps update from) to this repository, and download
links point at the latest one: https://github.com/yesmeck/harbor/releases/latest
