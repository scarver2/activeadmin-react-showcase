<!-- AGENTS.md -->

# ActiveAdmin React Showcase Agent Policy

Follow the machine-wide Rails, React, RSpec, Git, database, documentation, and
bin-script standards.

- Default branch: `master`; develop on descriptive `feat/`, `fix/`, `docs/`, or `chore/` branches.
- Initial production topology: one Rails host with SQLite, Solid Queue, Solid Cache, and Solid Cable.
- Do not add PostgreSQL or Redis without measured need and an explicit migration/operations plan.
- Keep schema and Active Record boundaries portable so PostgreSQL remains an easy scale-out option.
- All production SQLite files belong on persistent Kamal storage and require consistent snapshots, encrypted off-host replication, and restore drills.
- Keep rich showcase dependencies out of the `activeadmin-react` gem.
- Never deploy or publish from ordinary PR CI.

Repository documentation begins at [README.md](README.md) and [docs/README.md](docs/README.md).

## Theme pull requests

For every theme PR, generate example screenshots from the running test host or
Showcase using only synthetic data. Capture each theme at desktop and narrow
widths. Include both palettes when supported, before and after views for visual
fixes, and a JavaScript-disabled view for Heritage studies.

Commit the PNGs under `docs/screenshots`. Embed representative images directly
in the PR description under `## Example screenshots` with descriptive alt text,
the theme name, viewport width and state. Use URLs pinned to the commit that
contains the captures. Link the remaining evidence, record the tested source
and host versions, and verify that the embedded URLs serve the expected PNGs.
Refresh captures after visual changes and before marking a draft ready.
A link to a directory alone is insufficient.

—
Stan Carver II
Made in Texas 🤠
https://stancarver.com
