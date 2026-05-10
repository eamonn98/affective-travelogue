# TODO — Placeholder & AI-Generated Content to Replace

## Walk Data Files (`walks/`)

The following walk TOML files were generated as templates and still contain unfilled placeholder values (`0.0` coordinates, `YYYY-MM-DD` dates, `HH:MM` times, and `TODO` observation notes). They cannot be loaded into Neo4j until completed.

- [ ] `walks/ballymore-eustace.toml`
- [ ] `walks/blessington-greenway.toml`
- [ ] `walks/clane-sli-na-slainte.toml`
- [ ] `walks/cruagh-woods.toml`
- [ ] `walks/glendalough-spinc-trail.toml`
- [ ] `walks/glending-woods.toml`
- [ ] `walks/greystones-to-bray-head.toml`
- [ ] `walks/howth-cliff-walk.toml`
- [ ] `walks/mass-path-sorrel-hill.toml`
- [ ] `walks/moore-abbey-woods.toml`
- [ ] `walks/naas-ballycane-loop.toml`
- [ ] `walks/naas-lakelands.toml`
- [ ] `walks/naas-town-centre.toml`
- [ ] `walks/newbridge-town.toml`
- [ ] `walks/russborough-house.toml`
- [ ] `walks/slievethoul-saggart-hill.toml`
- [ ] `walks/ticknock.toml`

**Completed:** `kill-village-to-johnstown.toml`, `avon-ri-loop.toml`

---

## Frontend — UI Text

- [ ] **`frontend/src/views/Home.vue` ~line 258** — Fallback snippet text `"A journey through the quiet streets, where the patter of rain on cobblestones became a meditation..."` is never shown anymore (superseded by `Journal.vue` `getSnippet`) but should be removed or replaced if still reachable.

- [ ] **`frontend/src/components/ProfileDialog.vue` ~line 93** — Section labelled `"Preferences Placeholder"` indicates an unimplemented feature. Either implement or remove.

---

## Frontend — Hardcoded Defaults in Store (`frontend/src/stores/route.ts`)

- [ ] **`"Current Journey"`** (line ~49) — Default title for an in-progress walk. Replace with something derived from the route name or start location.
- [ ] **`"🚶"` / `"🌟"` / `"🌍"`** (lines ~50, ~200, ~238) — Emoji placeholders for walk mood/status. The `mood` field appears unused in the UI; consider removing it from the `Walk` type entirely.
- [ ] **`"Wanderer"`** (`frontend/src/stores/profile.ts` ~line 7) — Hardcoded default username. Should come from user input or be left blank until set.

---

## Frontend — Offline Mock IDs

- [ ] **`"mock-route-" + Date.now()`** and **`"mock-wp-" + Date.now()`** (`route.ts` ~lines 112, 147) — These mock IDs are used when the backend is unreachable. Routes and waypoints created offline are never synced back (the sync queue is partially implemented). Either complete the sync queue or make the offline state more explicit to the user.
