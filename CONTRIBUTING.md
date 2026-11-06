# Contributing

[Back to README](README.md)

## Team workflow

The team's [GitHub agreement](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/1114135/) specifies English repository content, `main` for finished versions and pull requests normally targeting `develop`. Existing UI text and older material include Spanish; retain user-visible labels when documenting current behaviour.

The [Jira and Git workflow](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/2195457/) describes `feature/<issue-key>-<summary>` and `bugfix/<issue-key>-<summary>` branches. Check the active ticket and current team conventions before starting work. Keep related changes together, explain their purpose in commits and link the relevant issue in the PR.

## Validation

Run these commands from `npi/` after [setup](npi/doc/SETUP.md):

```bash
fvm flutter analyze
fvm flutter test
```

For focused work, existing tests can be run individually:

```bash
fvm flutter test test/calendar_next_commitment_test.dart
fvm flutter test test/event_detail_screen_test.dart
fvm flutter test test/orientation_test.dart test/orientation_page_test.dart
```

Calendar tests exercise next-commitment selection. Event detail tests exercise rendering and missing data; they do not validate native sharing or QR reception. Orientation tests use fake dependencies and do not replace checking real device permissions and GPS.

For native sharing and location changes, include an Android device/emulator check. Feature guides provide manual scenarios. Report the commands run, their outcome and any unverified behaviour in the PR; a documented command does not imply it currently passes.

## Documentation changes

- Keep the README as the entry point; put setup detail and feature rules in their linked guides.
- Update feature status when implemented behaviour or limitations change.
- Link to code and dependency manifests instead of duplicating long implementations or dependency versions.
- Preserve use-case and ticket identifiers where they explain traceability.
- Distinguish current implementation, agreed design and product proposals. Review Confluence material against code before presenting it as current behaviour.
