<!--
   - This Source Code Form is subject to the terms of the Mozilla Public
   - License, v. 2.0. If a copy of the MPL was not distributed with this
   - file, You can obtain one at http://mozilla.org/MPL/2.0/.
   -->
<!-- TODO: Get a job -->
<img src="./docs/assets/zen-dark.svg" width="100px" align="left">

### `Zen Browser`

[![Downloads](https://img.shields.io/github/downloads/zen-browser/desktop/total.svg)](https://github.com/zen-browser/desktop/releases)
[![Crowdin](https://badges.crowdin.net/zen-browser/localized.svg)](https://crowdin.com/project/zen-browser)

Zen is a browser with the aim of pushing your productivity to a new level!

This fork of [Zen Browser](https://github.com/zen-browser/desktop) is being moved from Firefox to the Chromium engine. It currently builds a Zen-branded Chromium for macOS on Apple Silicon. Zen's own features, under `src/zen`, were written for Firefox and have not been ported yet.

<div flex="true">
  <a href="https://zen-browser.app/download">
    Download
  </a>
  •
  <a href="https://zen-browser.app">
    Website
  </a>
  •
  <a href="https://docs.zen-browser.app">
    Documentation
  </a>
  •
  <a href="https://zen-browser.app/release-notes/latest">
    Release Notes
  </a>
</div>

### Building

Building needs macOS on Apple Silicon and Xcode with its Metal Toolchain (`xcodebuild -downloadComponent MetalToolchain`). The Chromium checkout alone takes about 32 GB, and the first build takes hours.

```sh
npm run init    # fetch the Chromium version pinned in chromium.json and apply Zen's changes
npm run build
npm run start   # runs with a throwaway profile in engine/dev-profile
```

Zen's changes to Chromium live in `src/chromium`: `patches` holds one patch per modified Chromium file and `overlay` holds files copied over the checkout. To change Chromium, edit it in `engine/src` and run `npm run export`.

### Contributing

If you'd like to report a bug, please do so on our [GitHub Issues page](https://github.com/zen-browser/desktop/issues/) and for feature requests, you can use [GitHub Discussions](https://github.com/zen-browser/desktop/discussions).

Zen is an open-source project, and we welcome contributions from the community! Please take a look at the [contribution guidelines](./docs/contribute.md) before getting started!

#### Partners

Thanks to all the [sponsors](https://zen-browser.app/#sponsors) of Zen for their support and contributions, including:

<a href="https://blacksmith.sh">
  <img src="./docs/assets/blacksmith-yellow.png" width="350px"/>
</a>
