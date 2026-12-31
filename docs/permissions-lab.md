<!-- docs/permissions-lab.md -->

# Permissions Lab

Open **Developer Tools → Permissions Lab**. This is a session-local simulation for
authenticated administrators. It changes only these lab endpoints. Workspaces
are real personal saved views in the synthetic Showcase database. Favorites
persist and creating the sample is explicit.

| Request | Observer | Editor |
| --- | --- | --- |
| Index | Own names | Own names and queries |
| Create sample | 403 | One sample per owner |
| Favorite own workspace | 403 | Update |
| Favorite foreign workspace | 403 | 404 |

Open two tabs. Select editor, create a sample, then select observer in the other
tab. The first tab still shows editor controls. Submit its old favorite form
to see Rails refuse it, then reload. A request parameter cannot grant authority.
The signed-in session binds the simulation to its current owner. Users can
intentionally switch personas, so this is not an application-wide role system.

Run the request suite and `mise exec -- npm run browser:test -- permissions_lab` on a disposable test
database. Playwright exercises both JavaScript modes with keyboard submission.

—
Stan Carver II
Made in Texas 🤠
https://stancarver.com
