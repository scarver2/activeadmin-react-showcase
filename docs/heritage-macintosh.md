<!-- docs/heritage-macintosh.md -->

# Macintosh laboratories

The two studies consume [ActiveAdmin Themes #68](https://github.com/scarver2/activeadmin-themes/pull/68) at `d7d7c3a42dafd0f37e7e841c087107ea92772021`. Each route opts in on the server. The installed stylesheets come directly from the pinned gem. Read the [reference and licensing notes](https://github.com/scarver2/activeadmin-themes/blob/d7d7c3a42dafd0f37e7e841c087107ea92772021/docs/classic-macintosh.md).

| Route | Desktop | Narrow | Desktop without JS | Narrow without JS |
| --- | --- | --- | --- | --- |
| `/admin/macintosh_mono_laboratory` | [1440](screenshots/macintosh_mono-1440-js.png) | [390](screenshots/macintosh_mono-390-js.png) | [1440](screenshots/macintosh_mono-1440-no-js.png) | [390](screenshots/macintosh_mono-390-no-js.png) |
| `/admin/macintosh_color_laboratory` | [1440](screenshots/macintosh_color-1440-js.png) | [390](screenshots/macintosh_color-390-js.png) | [1440](screenshots/macintosh_color-1440-no-js.png) | [390](screenshots/macintosh_color-390-no-js.png) |

The test host used Ruby 4.1.0, Rails 8.1.4.1, ActiveAdmin 4.0.0.beta23, Tailwind 4.3.3 and Themes 0.2.0 on macOS 27.3.1 with Chrome 159.0.8154.113. The request suite exercises authentication, all 24 slots, escaping and GET filtering. The integration spec compares installed bytes. The browser spec exercises filter and reset with six synthetic accounts and a 1000px viewport height. At 390px the table scrolls locally and controls stack below it. The existing narrow JavaScript-disabled host header partly overlaps the breadcrumb above both studies.

To refresh, run `CAPTURE_SHOWCASE_SCREENSHOTS=1 mise exec -- npm run browser:test -- macintosh_laboratory` against a disposable test database. The browser server resets its test fixtures.

—
Stan Carver II
Made in Texas 🤠
https://stancarver.com
