<!-- docs/heritage-geos-gem.md -->

# Commodore 64 GEOS and Atari ST GEM

The Overview menu opens two separate server-rendered studies. Both consume the 24 roles from [Themes 152195d](https://github.com/scarver2/activeadmin-themes/commit/152195dc78482d0cd11757a318cc5508d0a1fc68). The host owns its synthetic accounts, routes, selection controls and links. The installed CSS matches the pinned source byte for byte.

| Laboratory | Desktop | Narrow | Desktop without JS | Narrow without JS |
| --- | --- | --- | --- | --- |
| `/admin/c64_geos_laboratory` | [1440](screenshots/c64_geos-1440-js.png) | [390](screenshots/c64_geos-390-js.png) | [1440](screenshots/c64_geos-1440-no-js.png) | [390](screenshots/c64_geos-390-no-js.png) |
| `/admin/atari_st_laboratory` | [1440](screenshots/atari_st-1440-js.png) | [390](screenshots/atari_st-390-js.png) | [1440](screenshots/atari_st-1440-no-js.png) | [390](screenshots/atari_st-390-no-js.png) |

Chrome on macOS used a 1000px viewport height with six synthetic records, ActiveAdmin beta24, activeadmin-react 0.4.0, Rails 8.1.4.1, Tailwind 4.3.3 and Ruby 4.1.0. Narrow screens move the launchers above the list. The table scrolls independently by keyboard. In the narrow fallback the shared header partly obscures the breadcrumb above both studies.

Run `CAPTURE_SHOWCASE_SCREENSHOTS=1 mise exec -- npm run browser:test -- retro_laboratory` with a disposable test database. The browser harness resets the test fixtures. The tests cover real GET controls, tab focus, submission, reset, native fallback, forced colors and reduced motion.

—
Stan Carver II
Made in Texas 🤠
https://stancarver.com
