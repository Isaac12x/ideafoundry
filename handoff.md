# Handoff: Issue #177 app intake support

- Added a notification for each newly created API submission, with a direct link to its Intake detail. Appends do not notify.
- Creation, attachment storage, and notification now share a transaction, so a failed attachment or notification cannot leave a partial submission.
- Duplicate `(source, source_reference)` API requests now return `409 Conflict` for both validation and database uniqueness failures.
- Added API request tests for notification, append behavior, duplicate references, capture-context persistence, and rollback after notification failure.
- Updated `GLOSSARY.md` and `CHANGELOG.md`.
- Focused validation: service and API controller tests pass (10 tests, 65 assertions); RuboCop passes on the touched Ruby files.
- `mise exec -- bin/ci` fails at JavaScript asset compilation: installed `@excalidraw/excalidraw` does not export `exportScene`. Ruby style, Importmap audit, all 292 JavaScript tests, setup, and production eager load pass; Rails and system tests stop at the same build error.
- Reverted generated `db/cable_schema.rb` changes; the app change does not require a migration.
- Live end-to-end verification is owned by the parent task agent.
