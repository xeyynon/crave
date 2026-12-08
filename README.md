# Crave

Campus food delivery by students, for students: a web app for ordering from the food
spots on the VIT-AP campus and having it brought to your hostel by another student.

**Live:** <https://crave-self.vercel.app>

> **This is a demo.** There is no backend. Menus and prices are samples, placing an
> order sends nothing anywhere, the delivery tracker only moves when you press a
> button, and signing up creates no account.

![Home page on desktop](docs/screenshots/home-desktop.png)

| Order | Review | Demo tracker |
| --- | --- | --- |
| ![Choosing items on a phone](docs/screenshots/order-phone.png) | ![Order review with totals](docs/screenshots/review-phone.png) | ![Demo order tracker](docs/screenshots/tracker-phone.png) |

## What you can do

- **Order:** pick a food area and a vendor, choose items (up to 10 of each) with optional
  instructions, and pick your hostel. "Review order" lists anything still missing.
- **Review:** see each line, the items total, the $2.00 delivery fee and the total,
  added up in whole cents so it's always exact.
- **Place a demo order:** get a reference like `DEMO-4821`. No delivery time is made up.
- **Track it (demo):** four steps (Order placed, Preparing, Out for delivery,
  Delivered), each marked Done, Now or Next. You move it forward yourself.
- **My orders:** your last 20 demo orders, each with its own page and tracker. Clear
  them when you like.
- **Sign up as a delivery partner (demo):** name, email, roll number, hostel block and
  password, checked as you go. Your details can be edited or removed later.
- **Everything is kept in your browser only**, and survives a reload. The password is
  never stored.

![My orders on desktop](docs/screenshots/my-orders-desktop.png)

## Flutter vs the original HTML site

Crave started in 2024 as a plain HTML, CSS and JavaScript site. This repository rebuilds
it in Flutter. The original site's files are still in the repository root for reference;
they are not deployed.

| Old HTML site | New Flutter site |
| --- | --- |
| ![Original home page](docs/screenshots/old-site-home-desktop.png) | ![New home page](docs/screenshots/home-desktop.png) |
| ![Original order page on a phone](docs/screenshots/old-site-order-phone.png) | ![New order page on a phone](docs/screenshots/order-phone.png) |

|  | Original HTML site | Flutter site |
| --- | --- | --- |
| Pages | 4 HTML files (home, order, sign-up, survey results) | 8 pages with their own addresses (`/order`, `/order/review`, `/orders/DEMO-4821`, ...) plus "Page not found" |
| Phone header | Links wrap onto three lines | Links move into a menu when they don't fit, including with large text |
| Placing an order | Goes through with nothing chosen; the summary reads "Selected Items: ..." with a random order number and "30 minutes" | Can't continue until items and a hostel are chosen; exact totals; clearly marked demo reference, no invented delivery time |
| Tracking | Fixed list of steps and a "[Map Tracking Simulation]" placeholder | Step-by-step demo tracker that only moves when you press a button |
| Sign-up | Says "successfully signed up" for any input (e.g. a one-character password) and keeps nothing | Checks every field, says plainly it's a demo, keeps your details (never the password) and lets you edit or remove them |
| Survey results | The full response sheets as an embedded PDF, including each respondent's email address | Counts for each of the 10 questions as bar charts (16 responses); no names or email addresses |
| Saving | Nothing survives a reload | Order in progress, last 20 demo orders and sign-up details survive a reload (browser storage only) |
| Footer | Instagram, LinkedIn and Gmail icons that fail to load | Made by @xeyynon, portfolio link, Back to top |
| Requests to other servers | Footer icons from `i.ibb.co` (failing) | None: fonts and the rendering engine are served by the site itself |
| Accessibility | Some labels (sign-up form, menu links); not tested | Screen-reader labels, keyboard use, colour contrast and large text sizes are covered by tests |
| Automated tests | None | 275 |
| Code size | 1,163 lines in 8 files | 4,321 lines of Dart in 40 files, plus 3,294 lines of tests |
| First load (measured locally, nothing cached, 2026-12-08) | 6 requests, about 321 KB (mostly the 304 KB logo) | 18 requests, about 9.4 MB (mostly Flutter's rendering engine) |
| Build step | None: the files are the site | `flutter build web` |

**What Flutter costs.** The first visit downloads far more (about 9.4 MB against about
321 KB), most of it the CanvasKit rendering engine; later visits can be served from the
browser cache. The page is drawn on a canvas, so search engines see much less of it than
of plain HTML, and text can't be selected or found with the browser's find-in-page the
way it can on an ordinary web page. For a demo of an ordering flow those trade-offs were
acceptable; for a content site they would not be.

## Built with

- [Flutter](https://flutter.dev) 3.47.6 (Dart 3.13.5), web target
- [go_router](https://pub.dev/packages/go_router) 18.1.5 for addresses and navigation
- [url_launcher](https://pub.dev/packages/url_launcher) 6.3.3 for links out of the app
- [shared_preferences](https://pub.dev/packages/shared_preferences) 2.5.6 for browser storage

All three packages are published by flutter.dev. No other packages are used.

## Project structure

```text
lib/
  app/        app shell, routes, header, theme
  core/       shared widgets (footer, golden snitch, page layout) and browser storage
  data/       sample menu and hostel blocks
  features/   home, order (choose, review, place, track, history), sign-up, survey, not found
  models/     menu and money (prices in whole cents)
test/         unit and widget tests
web/          index.html (loading screen), icons, manifest, vercel.json
assets/       logo, GitHub mark, Roboto font
```

The original website's files (`index.html`, `order.html`, `signup.html`,
`surveyresult.html`, `styles.css`, `script.js`, ...) sit in the repository root.

## Run it locally

You need Flutter 3.47.6 and Chrome.

```sh
flutter pub get
flutter run -d chrome
```

## Test

```sh
flutter analyze
flutter test
```

The 275 tests are Flutter widget and unit tests; they don't drive a real browser. Besides
the features above they check that every page fits at phone and desktop widths and at
1x, 1.5x and 2x text size, that text colours meet the 4.5:1 contrast minimum, and that
the password never reaches storage.

## Build and deploy

```sh
flutter build web --release --no-web-resources-cdn
```

The site is written to `build/web/`: plain static files, no server code.
`--no-web-resources-cdn` serves Flutter's rendering engine from the site instead of
Google's CDN, so the site makes no requests to other servers.

Deploy the `build/web/` folder to any static host. The app uses clean addresses
(`/orders`, not `/#/orders`), so the host must answer every address that isn't a real
file with `index.html`:

- **Vercel:** `web/vercel.json` does this and is copied into `build/web/` by the build.
  Deploy with `vercel deploy build/web --prod` from a folder linked to your Vercel
  project (or with `VERCEL_ORG_ID` and `VERCEL_PROJECT_ID` set).
- **Other hosts:** add the same "all paths go to `index.html`" fallback.

The `vercel.json` in the repository root turns off Vercel's automatic deploys from Git
pushes. Vercel can't build Flutter itself, so those deploys would publish the original
HTML files instead of the app.

## Limitations

- No backend: everything is a demo, and data stays in one browser.
- Sample menu and prices, shown in $ as on the original site.
- Survey results are shown as counts only (16 responses); the response sheets themselves are not published.
- Checked in Chrome only, not in Safari or on real phones.
- An `android/` folder exists from project setup, but only the web target is built
  and tested.

## Credits

- The original Crave website (2024), which this app rebuilds.
- [Roboto](https://fonts.google.com/specimen/Roboto), bundled in
  `assets/fonts/roboto/` under the Apache License 2.0 (see `LICENSE.txt` there).
- The GitHub mark from GitHub's [Octicons](https://github.com/primer/octicons) (MIT).
- The golden snitch in the footer is redrawn from the author's
  [kindofUI](https://github.com/xeyynon/kindofUI) footer.

Made by [@xeyynon](https://github.com/xeyynon). [Portfolio](https://suryapratik.vercel.app/).

No licence has been chosen for this project yet.
