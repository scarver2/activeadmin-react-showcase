<!-- DEVELOPMENT.md -->

# Development

## Toolchain

The repository pins Ruby 4.1.0 and Node 24.20.0 through mise. All project
commands resolve those runtimes without relying on an interactive shell.

```bash
bin/setup --skip-server
bin/doctor
bin/dev
```

`bin/dev` runs Rails, Vite, and the Solid Queue supervisor through `Procfile.dev`.
SQLite requires no separate service container.

## Local gem dogfooding

When `../activeadmin-react/lib` exists, commands that source `bin/_lib.sh` default
`ACTIVEADMIN_REACT_PATH` to the sibling checkout. The Ruby initializer and Vite
alias both use that path. To verify the locked 0.4.0 RubyGems release, bypass
the wrapper and run `env -u ACTIVEADMIN_REACT_PATH mise exec -- bundle exec rspec`
and `env -u ACTIVEADMIN_REACT_PATH mise exec -- npm run check`.

Keep the sibling checkout on an intentionally reviewed revision. The showcase
never rewrites or checks out that repository automatically.

## Application version

The Showcase uses unsuffixed `0.MINOR.PATCH` versions. Every merged PR advances
the version: new public capabilities increment MINOR and reset PATCH, while
fixes, compatibility work, documentation, tests, tooling, and refactors
increment PATCH. `ActiveadminReactShowcase::VERSION` is the canonical value.

## Data

```bash
bin/rails db:prepare
bin/rails db:seed
```

Development uses separate SQLite databases for primary data, Solid Cache,
Solid Queue, and Solid Cable. Models use portable Active Record types,
constraints, and indexes so PostgreSQL remains a straightforward future adapter
change rather than an architectural rewrite.

## Workflow

Develop each showcase on a focused `feat/<name>` branch. Analytics Dashboard,
Live Jobs / Operations Center, and the Lexical Editor are the first priorities;
do not combine them into one PR.

—
Stan Carver II
Made in Texas 🤠
https://stancarver.com
