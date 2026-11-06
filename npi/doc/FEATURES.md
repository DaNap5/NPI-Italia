# Feature status

[Back to README](../../README.md)

This inventory describes the checked-in implementation, not a test-pass report. The [Confluence use cases](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/6586369/) describe intended behaviour; differences below should remain visible until resolved in code or agreed requirements.

| Area / use case | Current implementation | Limitations or pending work |
|---|---|---|
| Accounts and session | Local registration, login, profile and logout; session restored at startup | No remote identity service; academic information is free text |
| Events CU-E1/E2 | CSV listing; ascending date order for guests; preferred categories first for signed-in users | Preferred categories are processed individually in preference order, not globally merged by date |
| Event detail CU-E3 | Fields, optional URL and loading/error states | URL is displayed as selectable text |
| Event sharing CU-E4 | Native text sharing and generated JSON QR | No receiving/scanning flow implemented |
| Events CU-E5/E7 | Not implemented | Saving/attending events is not connected to calendar |
| Event directions CU-E6 | Not implemented | No event-to-orientation route |
| Next commitment CU-C1 | Next future commitment for selected course; loading and empty states | Demo course selector; default GII_1; no user-course integration or authentication restriction |
| Calendar CU-C2–C6 | Not implemented as specified | No full week/month calendar, editing, schedule sharing, common-slot meeting or friend-location lookup |
| Orientation CU-O1–O3 | Manual floor-map/exterior selection; distance/proximity logic retained separately | GPS is not connected to the current entry flow; exterior view is provisional; no routing |
| Orientation CU-O4/O5 | Seven floor maps and 14 selectable zones with provisional text panels | No indoor directions; descriptions are bundled static content |
| Friends | List, add and remove locally registered users | One-way local relationships, no invitations or cross-device exchange |
| Groups | Tab and placeholder classes | No group management, scheduling or persistence |

## Product proposals retained in Confluence

- [Subsystems](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/6586391/) includes exploratory proposals for subjects, services, sharing and groups. It is not an inventory of delivered modules.
- [Gestures / interactions](https://npi-ugr-international.atlassian.net/wiki/spaces/NPI/pages/11272193/) proposes location-dependent home screens, event gestures, landscape calendar and flick zoom. Treat these as proposed work, not existing interaction contracts.
- Confluence's event ordering phrase “most recent first” is ambiguous against its chronological wording; current code sorts dates ascending. Agree the intended rule before changing it.

Update this inventory when a feature's observable behaviour changes. Keep ticket progress in Jira; avoid copying a changing sprint backlog into this document.
