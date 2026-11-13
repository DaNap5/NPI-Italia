# UX prototype: agreed product flow

[Back to README](../../README.md)

## Purpose and scope

This project is a mockup demonstrating how an accessible, welcoming application for someone new to the faculty could work. Most flows communicate a proposed user experience rather than provide production services. Distinguish visible design affordances, simulated interactions and implemented functionality when describing the product.

The current implementation target is a barebones UX mockup: show only the specified screens, controls and feedback needed to assess whether the flow is understandable and welcoming. Do not add decorative UI or extra information that has not been agreed.

The current design discussion focuses on **Getting somewhere** and **Explore faculty**. Calendar summary, event exploration and the “I can't find what I want” action appear on Home but are not part of the current UX scope.

## First launch

### Language

The first screen presents language choices with a country flag. Spanish is the only working choice in this mockup; tapping it continues directly to credentials. Other language choices may be visible to communicate that a real application should consider multiple languages, but they do not change the interface language.

The implemented language list emphasizes working Spanish with a dark blue tile. Unsupported language choices use a light blue tile with dark text. In the destination lists, the working route choice uses the dark blue treatment and inactive destinations use the light treatment.

### Credentials

The next screen asks whether the user has credentials and offers three choices:

| Choice | Presentation | Prototype behaviour |
|---|---|---|
| “Puedo escanear la TUI” | Green, affirmative action | Opens the camera QR scanner. The scanned text becomes a local username; there is no university database integration or credential verification. |
| “Tengo correo y contraseña” | Green, affirmative action | Opens a standard login screen. Credentials are not checked against a production account service. |
| Continue without credentials | Red action | Continues to Home as a guest. |

QR capture uses the device camera, but QR identity and email/password authentication remain simulations. Session state still distinguishes signed-in and guest users because the interface changes based on that state. A user who has completed first launch reaches Home on subsequent app openings.

## Home

Home is the landing screen after first launch and on later app openings. Its agreed elements are:

- A widget summarising the user's calendar. The calendar details are outside the current design scope.
- “Explorar facultad”, which opens the existing faculty view with floor maps and selectable blocks that show information about specific locations.
- “Explorar eventos”, present in the design but outside the current scope.
- “No encuentro lo que quiero”, present in the design but outside the current scope.
- A corner control whose presentation depends on whether the user has an active session. The exact control and its actions are not specified yet.

In the expanded schedule opened with “VER MÁS”, event and class cards respond visually to taps. Only items whose location is “Entrada principal” open a prompt showing that location and a single “Llévame” button; the five bundled schedule events currently qualify, including the Monday hackathon. Back or tapping outside dismisses this prompt. “Llévame” closes it and opens directions to the faculty entrance, where Android location is checked. Back from directions returns to the expanded schedule. Other cards remain on the schedule after their pressed feedback. This does not change the separate “Explorar eventos” catalogue.

For signed-in users, the schedule also shows up to four saved catalogue events. Each saved event card has a labelled delete button that asks for confirmation before removing the event from local storage. Classes and guest sample events have no delete button. Returning from “Explorar eventos” refreshes the schedule.

## Explore faculty

This module corresponds to the existing overhead ETSIIT view. Users explore the faculty floor by floor with a slider. Selecting a location polygon or marker shows more information about that place. Every information panel has a fixed-footer “Llévame” button with pressed feedback. Only the provisional square “Puerta de la facultad” zone on the ground floor advances: it closes the information panel and opens directions to the entrance, where Android location is checked. Other zones remain on their information panel. Back from directions returns to the Explore map.

## “Llévame a algún sitio”: destination inside ETSIIT

The implemented pre-guide question screens use large, vertically stacked blue
buttons with white labels. This treatment also applies to destination choices,
manual location choices, origin-method choices and the mock Google Maps action.
The origin floor map and its classroom confirmation retain their map and dialog
presentations. The image guides are unchanged.

The two routes planned for the prototype are from classroom 2.7 to the ETSIIT entrance, and from the ETSIIT entrance to the auxiliary building. “Puerta de la facultad” and “entrada de la ETSIIT” name the same place.

1. The Home action “Llévame a algún sitio” opens screen (1), which asks whether the destination is inside or outside the faculty. Choosing inside opens screen (2), a list of faculty destinations.
2. Only “Puerta de la facultad” advances from screen (2). Other destination buttons show their normal pressed visual feedback but do not navigate.
3. Selecting the entrance checks the current device location, requesting Android foreground location permission when needed. A reliable position within 750 m of ETSIIT takes the near branch; a reliable position beyond 750 m takes the far branch. If permission is denied, location is disabled or unavailable, the request times out, or its accuracy overlaps the 750 m boundary, screen (11) asks the user to choose “Estoy en la ETSIIT” or “Estoy lejos de la ETSIIT”.
4. If far, show a mock Google Maps option for reaching ETSIIT. Its Google Maps icon button is visible but does nothing. An X button returns to Home, ending the flow.
5. If near, screen (4) asks whether the user is in classroom 2.7, as a simulated precise-location suggestion. Yes opens the interactive indoor image guide to the entrance. No opens screen (5) to select an origin by QR or map.
6. The QR choice simulates scanning a location code and resolves the origin to classroom 2.7, then opens the same image guide. The code can be shown on another person's phone; no deployed faculty QR system is required.
7. The map choice reuses the floor-map presentation in an origin-selection mode. Tapping any polygon gives brief colour feedback. Only the classroom 2.7 polygon opens a confirmation showing its name and asking “¿Quieres seleccionar el aula 2.7 como origen?”. Confirming yes opens the same image guide. Other polygons do not open a confirmation or advance the flow.

The indoor image guide corresponds to screen (12). Its waypoint presentation and manual controls are specified below. Step counting and barometer data are possible future inputs, not part of this prototype. The Explore entrance and expanded-schedule event entries join this flow at the Android location check.

## “Llévame a algún sitio”: destination outside ETSIIT

1. Choosing outside on screen (1) opens screen (7), which asks where the user wants to go and shows several destinations outside the faculty. Only “Edificio auxiliar” advances. Other destination buttons give pressed colour feedback but do not navigate.
2. Selecting “Edificio auxiliar” opens screen (8), which says “Ve a la entrada principal de la facultad” and offers “Ya estoy en la Entrada” and “Llévame a la Entrada”. Screen (9) from the earlier sketch is no longer used.
3. “Ya estoy en la Entrada” opens the outdoor image guide, screen (10). It uses the same waypoint presentation and manual controls as the indoor guide (12). Manual progression works without GPS access. When GPS measures a distance of 35 m or less to the next waypoint, the guide asks “¿Has llegado?” once for that waypoint; confirming Yes advances, while No or dismissing the question leaves the current step unchanged.
4. “Llévame a la Entrada” joins the GPS/near-or-far decision used after screen (2). The near branch follows the classroom 2.7 origin and then guides the user through the entrance to the auxiliary building as one continuous five-waypoint route. The entrance is an intermediate waypoint, shown once; there is no continuation question or arrival state at the entrance in this combined journey.
5. In the far branch, the mock Google Maps option refers to the auxiliary building rather than ETSIIT. Its Maps button does nothing; X returns to Home and ends the flow.

## Waypoint image guides: screens (12) and (10)

Both guides use an ordered sequence of waypoints and the same barebones screen pattern. For the indoor route, the first large image represents the view from the classroom 2.7 door. The provisional images are black with the waypoint text centred. Real photos, arrow placement, precise locations, step counts and barometer readings will be supplied later.

| Route | Ordered provisional image labels |
|---|---|
| Classroom 2.7 to ETSIIT entrance | “Puerta 2.7” → “Lugar entre el Aula 2.7 y puerta facultad” → “Puerta facultad” |
| ETSIIT entrance to auxiliary building | “Puerta facultad” → “Lugar entre la puerta de la facultad y el edificio auxiliar” → “Puerta edificio Auxiliar” |

For the combined journey, concatenate these lists without repeating “Puerta facultad”: five waypoints total. At the entrance, its image remains the large current image and the small preview shows “Lugar entre la puerta de la facultad y el edificio auxiliar”; pressing Next advances to that outside waypoint.

For a waypoint that has a next waypoint, show:

- A large image of the current waypoint, with a directional arrow in a dark circle near the bottom of the image.
- A blue instruction panel pointing to the next waypoint, with text in the form “Indicaciones: ve hacia [nombre del siguiente waypoint]”.
- On GPS-tracked steps, a grey panel below the instruction shows “Xm hasta llegar”, rounded to whole metres. It shows a calculation or reached message when applicable, and disappears if location is unavailable while manual navigation remains possible.
- A smaller image of the next waypoint so the user can recognise the place to reach.
- Large left and right arrow buttons. Left moves to the previous step; right moves to the next step. The left button is absent on the first waypoint and the right button is absent on the last.

On advancing, the former next-waypoint image becomes the large current image, and the smaller image changes to the following waypoint. On the last waypoint, show its image large, remove the next-waypoint image, and show “Has llegado a tu destino” in a light-blue arrival panel with a large dark-blue “Volver a pantalla de inicio” button that opens Home. For the combined journey, the arrival state appears only at the auxiliary building.

On outdoor GPS-tracked steps, arrival detection uses the measured distance to the tracked waypoint (35 m or less) after checking that the location fix is valid. The “¿Has llegado?” question appears once per waypoint in a route. No, Back, or tapping outside keeps the current step; Yes advances, or returns Home when already on the final step. The same final waypoint is not prompted again after a confirmation from the preceding step.

Both guides allow manual advancement and backtracking with the on-screen buttons. On GPS-tracked outdoor steps, arrival prompts can also advance the guide; manual advancement is always available. Automatic advancement without confirmation using steps and barometer indoors or GPS outdoors belongs to a future implementation. Advancing with one phone shake is exploratory; a first-use tutorial would be needed if that interaction is later adopted.

### Screen inventory

Each entry records visible content and behaviour agreed so far. Exact composition, wording beyond the quoted labels, and visual assets still need review against the numbered sketches with the user.

| Screen | Visible content and controls | Result |
|---|---|---|
| (1) Destination area | Question asking whether the destination is inside or outside ETSIIT; two choices. | Inside opens (2); outside opens (7). |
| (2) Inside destination | Faculty places of interest presented as destination buttons. “Puerta de la facultad” is the working choice. | That choice advances to the GPS decision. Other buttons show pressed colour feedback only. |
| Location check | A progress indicator appears while Android supplies a current position. Android may show its native permission prompt. | Reliable distance within 750 m chooses near; reliable distance beyond 750 m chooses far. Uncertain or unavailable location opens (11). |
| (11) GPS unavailable | Question about location; “Estoy en la ETSIIT” and “Estoy lejos de la ETSIIT” choices. | The first chooses the near branch; the second chooses the far branch. |
| Far branch | Mock Google Maps option shown as a button with its icon, plus an X close button. Its destination label is ETSIIT for the inside route or “Edificio auxiliar” for the outside route. | The Maps button does nothing; X returns to Home. The screen number needs confirmation. |
| (4) Suggested origin | Question asking whether the user is in classroom 2.7, with Yes and No choices. | Yes opens the indoor image guide; No opens (5). |
| (5) Choose origin method | Options to scan a location QR code or select a position on the faculty map. | Both can establish classroom 2.7 as the origin. |
| QR origin scan | Camera/QR mock screen with a “Simular lectura de QR” button. | The button selects classroom 2.7 and opens the image guide. No camera access or QR reading occurs. |
| Map origin selection | Faculty floor map and floor slider in selection mode. All polygons briefly change colour when pressed. | Only classroom 2.7 shows its name and an origin confirmation; confirming Yes opens the image guide. |
| (12) Indoor image guide | Current waypoint image with directional arrow and instruction, next-waypoint preview, and manual left/right controls. | Advances from classroom 2.7 to the ETSIIT entrance. The entrance is the final waypoint for this route alone, or an intermediate waypoint in the combined journey. |
| (7) Outside destination | Question asking where to go; outside destinations include “Edificio auxiliar”. | Only “Edificio auxiliar” opens (8); other buttons show pressed colour feedback only. |
| (8) Get to the entrance | “Ve a la entrada principal de la facultad”, “Ya estoy en la Entrada” and “Llévame a la Entrada”. | The first action opens (10); the second joins the GPS/near-or-far decision. |
| (10) Outdoor image guide | The same image, arrow, instruction, preview and manual left/right controls as (12), using provisional waypoint images. | Advances from the ETSIIT entrance to the auxiliary building; the last waypoint shows arrival and a Home button. |

## Decisions still to capture

- Exact sign-in screen states, validation feedback and QR identity rules.
- The signed-in and guest corner controls and their destinations/actions.
- The real waypoint photos, arrow directions and sensor data for later implementation.
- Any other Home content, navigation rules or accessibility behaviour confirmed during the walkthrough.

## Implementation checkpoint

Home has separate “Explorar facultad” and “Llévame a algún sitio” actions. The Explore map has a provisional entrance polygon; only that zone’s “Llévame” button opens directions. The expanded schedule also opens directions for events at “Entrada principal”. All three entries use the Android location check in directions to choose near or far. If location cannot be resolved reliably, it opens the manual choice on screen (11). Both destinations retain their selected route through the directions flow. The mock Maps button and secondary destinations only show pressed feedback. “Sí” on (4) opens the indoor or combined guide according to the destination; “Ya estoy en la Entrada” on (8) opens the outdoor guide. Both guides use provisional images and arrows.

“No” on (4) opens (5), with QR and map origin choices. The orientation QR screen still has a camera placeholder and a simulation button; it does not use the real scanner from TUI sign-in. The map choice opens the existing floor view in a separate selection mode, initially on the second floor. Its aula 2.7 polygon is provisional and appears only in this mode; the precise classroom geometry remains unknown. Only aula 2.7 opens an origin confirmation. `InsideView` owns floor-map presentation, informational panels and generic selection feedback; `OriginMapPage` supplies the provisional classroom zone and owns its confirmation. The standalone Explore map opens location information from markers or polygons. Home lives in `ui/home/widgets/schedule_screen.dart`; the former `OrientationPage` and calendar schedule screen are removed. Check the code for the current state as work progresses.
