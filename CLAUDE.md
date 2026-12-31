# morrow — notes for Claude

Personal calendar PWA for one user (Korean UI, 존댓말 copy). Static files served by GitHub Pages; sync through Supabase. No build step, no framework: `index.html` holds all markup, CSS and JS in one IIFE.

## Layout of index.html
- CSS tokens on `:root` with dark-mode overrides (`prefers-color-scheme` + `[data-theme]`). Mobile first; `@media (min-width: 900px)` switches the day sheet into a right-hand panel.
- Script sections, in order: constants & tag colours (`CATS`, `applyCatStyles` writes `.c-<tagId>{--bc:…}`), Korean public holidays (`FIXED` + `EXTRA[year]` — **add the next year's lunar holidays / 대체공휴일 each year**), `state`, storage/sync, month grid (`weeksOf`, `layoutBars` lays out multi-day bars in lanes), day sheet (`renderDetail` → events, tasks with subtasks, drag-reorder by `.grip`), drawer (tag manager), editor (event / task mode), swipe handling, `startSync()` at the end.
- `persist()` is the single hook after any data mutation: it diffs `state.events` / `state.tasks` / `CATS` against `synced` and queues changed rows.

- Korean IME: `renderDetail()` is held while a composition is in progress (`composing`), and Enter during composition is queued until `compositionend`. Clear an input's value before re-rendering, because `renderDetail()` restores the focused input's value.

## Data model (Supabase table `items`, see supabase/schema.sql)
One row per thing, keyed `(user_id, kind, id)`; `data` is the JSON body.
- `kind = 'event'`: `{id, title, start, end (YYYY-MM-DD), allDay, st, et (HH:MM or ""), cat, memo}`
- `kind = 'task'`: `{id, title, date, done, order, subs?: [{id, title, done}]}` — tasks show only in the day sheet, never on the grid. Sort by `order` then `id`.
- `kind = 'meta', id = 'cats'`: `{list: [{id, name, color}]}` — user-editable tags; events may reference a deleted tag (rendered grey).
RLS: each user reads/writes only their own rows. Realtime publication is on.

## Sync rules
- Writes go to an outbox in localStorage (`morrow-outbox-v1`) and flush in order; a failed flush stays queued and retries on `online` / app focus / every 2 min.
- `pull()` = flush, then full select, then overlay any still-queued ops. Runs on start, on `visibilitychange` → visible, on `online`.
- Realtime `postgres_changes` updates the open view live; rows with a pending outbox entry are ignored (local wins).
- `morrow-cache-v4` holds the last state for instant first paint. Signing out clears cache and outbox.
- With an empty `config.js` the app runs in local-only mode (localStorage `morrow-calendar-v3`).

## Working on it
- Serve locally: `python3 -m http.server 8000`.
- After changing cached files, bump `VERSION` in `sw.js` if the change must reach installed devices on the next open rather than the one after.
- Test with Playwright by injecting a fake `window.supabase` before load (startSync uses an existing global instead of loading vendor/supabase.js).
- Keep personal data (backups, exports) out of the repo — it is public for GitHub Pages.
