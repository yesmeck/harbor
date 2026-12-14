# harbor-site

The landing page for [Harbor](https://github.com/yesmeck/harbor), a native Docker app for macOS and Linux.

Plain HTML and CSS, no build step: `index.html`, `style.css` and the app icon (copied from the Harbor repo's
`assets/`). Open `index.html` in a browser to preview it.

Every push to `main` deploys the site to GitHub Pages (`.github/workflows/pages.yml`):
https://yesmeck.github.io/harbor-site/

The page's text follows Harbor's README. Download links point at the latest release of `yesmeck/harbor`.
