# Op Board Planner

Implemented in development build 0.1.0.209. Automated checks and packaging are separate from the pending Arma acceptance tests below.

## Entry points

- Eden: place **Fieldlink > Op Board Planner**, open its attributes, then **Open Op Board Planner**. Anyone authoring the mission can use it. **Use draft in Eden module** retains the working plan in that module's attributes when you accept the attribute dialog.
- Zeus: place **Op Board Planner**. The local curator placement handler opens the editor, without requiring a tablet or a battlefield-commander login.
- Tablet: battlefield commander, **Op Board > Full-map planner / Load file**. An existing tablet draft opens as a private copy.

The editor uses a full-screen native Arma map with a scrollable control panel. It reuses Fieldlink's existing marker menus, freehand/straight drawings, marker gestures, polygon phases, clipping and review renderer. It does not change the user's tablet role. Closing restores the tablet's previous private draft and display.

## Authoring

Double-click the map to place/edit markers. Select a marker to expose its color and Move Marker controls. Hold Rotate (default Ctrl) or Resize (default Alt) while dragging. Both controls remain rebindable under **Configure > Controls > Configure Addons > Fieldlink / Tablet**, including the Eden editor.

Select Phase Area, click corners, then click Start to close the polygon. Points can be selected and moved, deleted or undone. Crossing edges are rejected. Confirm Phase retains the map and starts the next outline. Complete Phase Placement exits point placement and leaves the phase list available for names, descriptions, ordering, boundary editing and clipped review. Unfinished outlines must be confirmed or cleared before saving, publishing or accepting the Eden module draft.

Import Existing Map Markers lists visible mission markers, with existing Eden selections checked. Import copies selected entries; it never changes or deletes originals. Configured icon classes retain their symbol, label, rotation, bounded size and palette/custom color. Imported custom icons require the same marker addon on the author, server and recipients. Rectangle and ellipse markers become drawing outlines. Unsupported shapes, unavailable icon classes and over-limit entries are reported rather than silently substituted. Area fill styles are not exported.

Existing limits remain: 64 drawing strokes (64 points each), 96 markers, 24 phases (128 points each), 80-character operation/phase names, 2,000-character phase descriptions and a 180,000-character serialized plan. Marker sizes remain 0.5 to 3. No arbitrary texture paths or executable SQF are accepted from files.

## Files and private work

Save Draft and Save As / Export write `<mod folder>/Op Boards/<name>.flop`, beside the loaded Fieldlink DLL. The folder is created on first use. Exports are intentionally **unencrypted and portable**, separate from the Windows-account-encrypted `saves` store. Send the `.flop` file to another mission maker, place it in their Op Boards folder and press Refresh while Arma is running.

The file list shows operation name, terrain, phase count and modification time in UTC. Open Private Draft loads for editing without publication. **Load and Publish** loads and publishes to the selected receiving side. It creates a separate operation by default; replacing an existing operation is explicit and confirmed. Files from another terrain or with invalid content cannot be loaded.

Files contain an ASCII numeric Unicode-codepoint array encoding the versioned SQF data envelope `[1, terrain, plan, stablePhaseIds]`. They are parsed using `parseSimpleArray`, never `compile`. Names are limited to 64 ASCII letters/numbers/spaces/underscores/hyphens, excluding reserved Windows names and leading/trailing spaces. The native API rejects traversal, links, directory targets and oversized transfers. Explicit replacement uses atomic file replacement and retains a `.bak`. Runtime Op Boards files are excluded from Git and HEMTT packaging.

Save Draft overwrites the current file; Save As / Export confirms an existing filename. Closing with private changes, an unfinished outline or a pending publication prompts before discarding. Exported files remain editable. No module or saved file publishes automatically on mission startup.

## Publication

Only an authenticated battlefield commander with a tablet, or an assigned Zeus curator, can publish. The server verifies the caller's network ownership, session/curator identity, terrain, plan schema, ordered transfer bounds, target side and revision. Client-side access is not authority.

Edit Private Copy downloads a published operation into the local editor. The live operation remains unchanged until **Publish Changes**. Stable phase identifiers preserve the active phase across renaming, reordering and boundary edits. Deleting the active phase requires selecting its replacement before publishing. A revision conflict retains the private work and offers **Publish as separate operation** rather than overwriting newer work. Upload retries reuse their token until confirmed to avoid duplicate publication after a lost acknowledgement.

Plans are held in the existing mission operation registry and use the existing side-filtered tablet snapshots, phase following, auto-switching and JIP retrieval. Zeus can inspect operations across sides; commanders can inspect operations on their own side. Receiving side can be selected for a new publication. A replacement must retain its operation's side. Live operations remain mission-scoped; export is the portable persistence mechanism.

## Ownership, dependencies and diagnostics

- `addons/tablet/`: planner dialog, Eden/Zeus entry points, browser panel, schema, local state, imports and server publication.
- `addons/main/native/portable_store.hpp`: bounded portable file store, reached through the existing voice extension command dispatcher. Existing encrypted settings are unchanged.
- Explicit module dependency: `A3_Modules_F`. Existing CBA settings/keybind and Chromium dependencies are reused.
- All new RPT messages use the shared default-off Enable RPT Debug gate. File operations, planner opening, publication and rejection messages are available when enabled; plan bodies are not logged.

Engine API references: [Eden marker selections](https://community.bistudio.com/wiki/get3DENSelected), [browser actions](https://community.bistudio.com/wiki/ctrlWebBrowserAction), [browser events](https://community.bistudio.com/wiki/CT_WEBBROWSER). Existing Fieldlink marker/drawing/polygon implementations are reused; no third-party reference files were changed.

## Validation and runtime acceptance

Automated checks: production plan validation/geometry and revision/active-phase policy; production server authorization, ordered chunks, repeat-token publication and side isolation with engine/transport shims; browser payload encoding, overwrite/unsaved prompts, terrain blocking and panel width; native file roundtrip, reopening, plaintext portability, listing, replacement/backup, invalid names and bounds. Full native audio tests and default-off RPT checks also pass.

Pending in Arma:

1. Open the module in Eden, draw/import markers, use both rebound gestures, create and edit multiple polygon phases, accept module draft, save/reopen the mission and export.
2. Place the Zeus module with no tablet, then test the BFC tablet entry. Check map/browser focus, scrolling, radio PTT, Escape warning, close/return and unchanged tablet permissions.
3. Copy a file between two PCs/accounts. Refresh without restarting. Test 6/10-digit terrain grids, wrong terrain, missing marker addon, existing filenames and a read-only mod directory.
4. Dedicated server: publish to each selected side, verify ordinary users cannot publish and cannot see opposing plans, and verify late joiners receive the published phases.
5. Two authorized editors: reorder/rename the active phase, delete it and select a replacement, publish concurrent edits, resolve the revision conflict as a separate operation. Verify private edits remain invisible before publication.
6. Test lost acknowledgements/retry, disconnect during upload, curator reassignment, role revocation and mission restart. Confirm no mission-start auto-publication.

No installed-copy update or Workshop publication is part of this change.
