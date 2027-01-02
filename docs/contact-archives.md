<!-- docs/contact-archives.md -->

# ABBU Contact Archive Inspector

Showcase 0.39.0 begins [#152](https://github.com/scarver2/activeadmin-react-showcase/issues/152)
with an authenticated, native Rails inspector at `/admin/contact_archives`.
The review workflow adds bounded synthetic import. Apple archive round trips remain unverified.

## Provenance and ownership

The application consumes `abbu` 0.9.0 from accepted upstream revision
`77eaedaeb0e5d328957c53df7dd5d04134cd4ffa` (upstream default branch is `main`).
Parsing, normalization, duplicate evidence and CSV/JSON/vCard writing belong to
[abbu](https://github.com/scarver2/abbu). No format implementation is copied into Showcase.

`data/contact_archives/Northstar.abbu` contains three handcrafted XML plist
records, authored for this demonstration. All names, organizations, addresses,
reserved `example.test` domains and 555 phone numbers are fictional. No private
contact archive, Apple database, image or institutional data is included.
The bundle is a legacy-parser fixture, **not proof of Apple Contacts import compatibility**.

Fixture SHA-256 receipts:

| Record | SHA-256 |
| --- | --- |
| avery-alternate.abcdp | `0bbdef216bd3747f3aa178965552bea51a26661271b1b1e3d30a3e7d10385640` |
| avery.abcdp | `9cfc92a064ca982bf1acdda73de9aeab9b7c5e836f5d548fb2f6bb648c8d9ab1` |
| jordan.abcdp | `f934623b9a36e2dced9e8110d48d483131cb1f190fe5706dfb2927815229ccbe` |

## Executable mapping

| Source field | Normalized Ruby field | Inspector |
| --- | --- | --- |
| First / Last | first_name / last_name / full_name | Contact heading |
| Organization / JobTitle / Department | company / job_title / department | Native attributes |
| Email / Phone values | emails / phones with labels | Escaped JSON field lists |
| Address values | structured addresses | Escaped JSON field list |
| URLs / RelatedNames / SocialProfile / Note | urls / related_names / social_profiles / notes | Escaped JSON field lists |

The fixture deliberately includes differing job titles and a shared email and
international phone. The UI displays only those exact shared-value signals from
`Abbu::Utils::Deduplicator`, not its scores or probabilistic identity labels.
Shared values do not establish identity; nothing is automatically merged.

## Safety and progressive enhancement

- Administrator authentication protects the inspector and every download.
- The parser receives only fixed committed directories with strict parsing.
- No arbitrary path, archive extraction, live-store access or user-supplied image decoding is exposed.
- No CRM record is written by inspection or downloads; no database migration is needed.
- Rails escapes fixture text, including a deliberate script-shaped note.
- Three allowlisted formats delegate to upstream exporters using an automatically
  cleaned temporary file; responses are attachments, private/no-store and nosniff.
- Export-only contact copies omit absolute parser source paths while retaining
  relative provenance; neither the upstream parser nor its original contacts are mutated.
- The complete current workflow works without JavaScript. React adds a field selector
  for fields omitted from the CRM projection. Rails renders the entire comparison.

## Reviewer workflow

Select the three files in the committed Northstar.abbu bundle. Rack handles multipart storage. Rails accepts only the three filenames with identical contents and a 4 KiB per-file limit. Set a request body limit at the ingress as well. Rails parses the byte-identical committed copy. Verification records the administrator ID in the session and clears any previous import receipt.

Choose the Avery profile and job title separately or skip Avery and include Jordan. Preview and export copies before import. The first email is the CRM key. Unspecified fills missing job titles. Every row gets the Operations lead role. An exact replay leaves records untouched. A conflicting email rolls back the batch. CRM has no fields for images, secondary email addresses or phone numbers. The normalized downloads preserve the chosen source profile.

## Inspect the CRM projection in 0.48.0

Verify Northstar, choose Morgan and Operations Lead, include Jordan, select a
destination and import. The last successful import records the destination ID,
ordered contact IDs and canonical choices in the authenticated session. Each
CRM download reloads those IDs in that account and checks every mapped value
against the fixture. Request parameters cannot widen the selection. A change,
deletion or move invalidates the receipt. Reverify to start a new review.

| Field | CRM | CRM downloads |
| --- | --- | --- |
| First and last names, first email | Preserved | JSON, CSV and vCard |
| Job title | Selected title or Unspecified | JSON and vCard only |
| Account and relationship role | Assigned during import | Omitted |
| Additional email, labels, phones, address, notes, name decorations, organization, department, links and social fields | Source only | Omitted |

Source downloads and CRM downloads have separate names. The JSON regression
compares reopened values with persisted CRM columns. Unsupported ABBU requests
return 404. No original Apple archive can be reconstructed from this projection.

## Beacon SQLite sample

Beacon is an independent, read-only parser example. It uses the pinned gem’s
empty synthetic v22 test schema, with two fixed fictional rows and no CRM input.
Nova has a 32 × 32 solid blue swatch. Kit has no image. The preview checks the
fixed path, excludes symlinks, bounds reads to 1,025 bytes and requires the
exact digest and at most 1 KiB. Arbitrary SQLite uploads remain disabled.

Run `mise exec -- bundle exec ruby script/build_beacon_fixture.rb` in a clean
checkout with libvips. It creates a fresh tmp/Beacon.abbu and refuses to replace
an existing destination. SQLite and libvips versions can affect file bytes.
The committed samples have these SHA-256 digests.

- AddressBook-v22.abcddb `a12a168a6eef5dfc363b6e24bf7d174dedaef26bdca15b277e2efca9fbdf9ada`
- Images/blue.png `1fdd880c78e3ca3259490d9609373b20a37e08c8b58d798136197b5fb6343b4e`

## Remaining #152 acceptance

[Upstream Apple experiments](https://github.com/scarver2/abbu/pull/90) document
the risk of losing committed changes if a write-ahead log is dropped. The
[writer](https://github.com/scarver2/abbu/issues/88) and
[certification](https://github.com/scarver2/abbu/issues/89) remain prerequisites.
Keep #152 open until a reviewed upstream version can produce a compatible
archive from selected CRM rows, reopen it and compare the preserved fields.

## Verification

Request/service specs cover real parsing and exporter behavior, fixture field
preservation, exact evidence, escaping, authentication, format rejection and
read-only integrity. Chromium covers native inspection/download with JavaScript
enabled and disabled, desktop and narrow/dark presentation.
Historical 0.39.0 gates: 800 RSpec examples, zero failures (94.47% line / 85.00% branch
coverage); 324 frontend tests with 100% coverage; TypeScript and Vite build;
613 Ruby files without offenses; RBS validation; zero Brakeman warnings; two
Chromium scenarios passed. No migrations or new frontend runtime dependencies.
Use the existing [testing](testing.md) and [deployment](deployment.md)
procedures; no new remote service is introduced. Downloads do not log contact
payloads; existing request telemetry remains applicable.

![Native inspector](screenshots/contact-archive-inspector.png)

![Narrow dark inspector](screenshots/contact-archive-inspector-narrow-dark.png)

Screenshot SHA-256 receipts (Chromium, synthetic fixture only):

- Desktop: `88ef457c1b35e941236905041ea439fac5a89a36806cfadd80ad85d499302013`
- Narrow/dark: `2b89dbd08bbcc1005715ab6204a7992c197b309eef5cdab90a5fb37303c944bc`

## CRM captures in 0.48.0

Use `CAPTURE_CRM=1 mise exec -- npx playwright test test/browser/contact_archives_review.spec.ts`
in an isolated test checkout. The browser server resets the test database.
The captures use Chromium, the synthetic selection above and abbu 0.9.0.
Each filename records JavaScript mode and viewport width. SHA-256 follows each link.

- [crm-js-1280.png](screenshots/crm-js-1280.png) `71bdffa02501c3a1c3d1adb7e51ed48bce2bedd01d0a365e7ddb60ddbaddafed`
- [crm-js-390.png](screenshots/crm-js-390.png) `d2625b63b2cdd48604b300514447d88033b67b844c8581b316eb63e55d60b24e`
- [crm-native-1280.png](screenshots/crm-native-1280.png) `3f2cec7412155cbaf0dcaf111a043aaf503e8555f1c18c4b4c17bd5e4cf7a691`
- [crm-native-390.png](screenshots/crm-native-390.png) `9dbbff587c5cce63317ac4a753d80186310c10efc54b4fa6400ec22f4170ec65`

—
Stan Carver II
Made in Texas 🤠
https://stancarver.com
