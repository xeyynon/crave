# Crave (Flutter web)

**This is a demo. There is no backend: no real orders, no real accounts, no real deliveries.**

Crave is an idea for peer-to-peer food delivery on campus, by students for students in
the VIT-AP hostels. This repository rebuilds the earlier Crave website (plain
HTML/CSS/JS, live at <https://crave-self.vercel.app>, source at
<https://github.com/xeyynon/crave>) as a Flutter web app.

## What works

| Address | Page |
| --- | --- |
| `/` | Home |
| `/order` | Pick items from a sample menu |
| `/order/review` | Review the order before placing it |
| `/order/placed` | Demo confirmation with a reference such as `DEMO-4821` and a demo delivery tracker you move forward by pressing a button |
| `/orders` | My orders: the demo orders placed in this browser |
| `/orders/<reference>` | One saved demo order, with the same tracker |
| `/signup` | Demo sign-up as a delivery partner, and editing the saved details |
| `/survey` | Survey results: not published yet (the original results file contains respondents' contact details) |

Any other address shows "Page not found".

What is not real:

- The menu and prices are sample data. Prices are shown in $, as on the original site.
- Placing an order sends nothing anywhere. The reference (`DEMO-xxxx`) is made up in the browser.
- The delivery tracker does not follow anyone; it only moves when you press the button.
- Sign-up creates no account.

## Where data is kept

Only in your own browser's local storage (through the `shared_preferences` package).
Nothing is sent to a server. What is stored:

- the order you are building,
- the last 20 demo orders you placed,
- the sign-up details: name, email, roll number and hostel.

The password typed on the sign-up form is never stored. Clearing this site's data in
your browser removes all of it.

## Run it locally

You need Flutter 3.47.6 (Dart 3.13.5) and Chrome.

```sh
flutter pub get
flutter run -d chrome
```

## Test and check

```sh
flutter test
flutter analyze
```

`flutter test` runs widget and unit tests; they do not drive a real browser.

## Build

```sh
flutter build web --release --no-web-resources-cdn
```

`--no-web-resources-cdn` serves Flutter's rendering engine (CanvasKit) from the
site itself instead of Google's CDN. Together with the bundled Roboto font, the
built site makes no requests to other servers (checked in Chrome, 2026-12-08).
The trade-off is a bigger `build/web/` folder (about 42 MB on disk); how much a
visitor actually downloads was not measured.

The site is written to `build/web/`. It is a plain static folder (HTML, JavaScript,
WebAssembly, fonts, images) with no server code.

## Deploy

Upload the contents of `build/web/` to any static host.

The app uses clean addresses (`/orders`, not `/#/orders`). That means the host must
answer every address that is not a real file with `index.html`; otherwise opening
or reloading a page such as `/orders` directly gives the host's 404 page.

- **Vercel:** already set up. `web/vercel.json` is copied into `build/web/` by the
  build and sends every path to `/index.html`. Vercel serves real files (scripts,
  fonts, images) before applying that rule, so they still load.
- **Any other static host:** add the same "all paths go to `index.html`" fallback in
  that host's own way.

## Known limitations

- No backend; everything above is a demo.
- Sample menu and prices.
- Not checked in Safari or on real phones.
- An `android/` folder exists from project setup, but the Android app is not built or
  tested. Only the web target is supported.

## Screenshots

TODO: screenshots will be added under `docs/`.

## Built with

- [Flutter](https://flutter.dev) (web)
- [go_router](https://pub.dev/packages/go_router) for addresses and navigation
- [url_launcher](https://pub.dev/packages/url_launcher) for links out of the app
- [shared_preferences](https://pub.dev/packages/shared_preferences) for browser storage

All three packages are published by flutter.dev.

## Credits

- The original Crave website: <https://crave-self.vercel.app>
  (<https://github.com/xeyynon/crave>). This app is rebuilt from it.
- Roboto font, bundled in `assets/fonts/roboto/` so the app's text font is served
  from the site itself. Licensed under the Apache License 2.0; see
  `assets/fonts/roboto/LICENSE.txt`.
