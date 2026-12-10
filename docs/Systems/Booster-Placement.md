# Booster antenna placement

Deploy from ACE Self Interaction > Equipment or the non-ACE scroll action. The preview follows your aim about 2.5 m ahead and finds the nearby supporting surface below that point. Roofs, floors, platforms, bridges and slopes are supported. Aim up/down and move to select the desired level. Green means a nearby support was found, not that all model clipping has been ruled out. Judge physical fit using the preview.

Default controls under Fieldlink addon controls: Ctrl+Enter confirms, Ctrl+Backspace cancels, Ctrl+Left and Ctrl+Right rotate five degrees. These controls only consume input during placement. The antenna remains in inventory until server confirmation. Rejection displays its reason and leaves the item available.

Cancel, death, incapacity, vehicle entry, respawn and removal of the item delete the local preview. Preview antennas do not boost radios. Confirmation registers one world antenna; collapse returns it. Objects placed on moving supports do not attach or travel with them.

## Placement rules and provenance

Reviewed ACE3 Fortify revision [2f73ba36](https://github.com/acemod/ACE3/tree/2f73ba36c9636e98e68a8a7fdebd310971047bcf/addons/fortify), including deployObject, deployConfirm, canFortify and addDeployHandler. Its default placement lacks a blanket collision/slope veto; mission callbacks can add restrictions. Fieldlink adopts that permissive fit policy without copying code or importing Fortify tools, budgets, build areas or callbacks. ACE source license reviewed: GPL-2.0-or-later. No new dependency.

Fieldlink retains its own nearby-support requirement, finite-coordinate checks and five-metre reach boundary. ASL surface probing uses GEOM/ROADWAY and bounded terrain fallback, with no terrain-relative elevation restriction. Visual model base is aligned in world coordinates. Confirmation waits for preview deletion, then the server recalculates support. This is not a complete Fortify placement UI or an unrestricted floating-object system.

## Runtime QA

- Place on flat ground, a raised floor, roof, platform, bridge over water and slope. Compare preview/final position and tripod contact.
- Aim between levels and near ledges; verify no unexpected snap to a roof above or distant ground below.
- Confirm/cancel repeatedly; verify inventory counts and no active preview bonus.
- Test no support, out-of-reach position and underside; check helpful rejection reasons.
- Test cleanup on death, unconsciousness, vehicle entry, respawn and item removal.
- Repeat with ACE and without ACE and with rebound controls.
- Dedicated multiplayer: only owner sees preview, all see final antenna, one item consumed, collapse/range behavior unchanged.
