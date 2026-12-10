# Vehicle rescue beacon

## Current implementation: 0.1.0.75

`addons/beacon` owns the model, materials, gameplay, vehicle equipment slot, CBA settings and rescue map. It uses the radio addon's surface/snap helpers and the jamming addon's Signal Tool handset. The accepted v06 vehicle-worn art, corrected shadow volume and spring animation are unchanged.

### Vehicle equipment and ground lifecycle

Eligible land vehicles, aircraft and ships, including modded subclasses with inventory capacity, receive one stored equipment slot at initialization. The server checks new vehicles every three seconds. This is not an inventory item and consumes no cargo capacity. Taking it does not automatically replenish it.

1. Walk within seven metres of a stationary vehicle and use **Grab Rescue Beacon**. ACE interaction is used when ACE is loaded, otherwise the scroll menu.
2. Position the local packed-beacon preview. Ctrl+Enter confirms, Ctrl+Backspace cancels, Ctrl+Left/Right rotates. Controls are rebindable under Fieldlink / Rescue Beacons. Booster/jammer placement is mutually exclusive.
3. Confirmation consumes the vehicle slot and places a packed, silent physical beacon. Cancellation leaves the vehicle slot untouched.
4. Walk within three metres and use **Set up rescue beacon**. Remain alive, conscious and on foot nearby for three seconds total, including the animation; setup assigns the deploying side and begins broadcasting.
5. **Pack rescue beacon** stops transmission immediately. After ten seconds it remains folded on the ground. It never becomes an item.
6. **Move Rescue Beacon** reserves the packed object for that player and starts the same preview. Confirmation relocates the original object. Cancellation preserves its original position. The original is locally hidden only during that player's preview. A heartbeat timeout, death, disconnect or vehicle entry releases the reservation. A deployed beacon remains independent of its original vehicle.
7. **Return to Vehicle** stores the packed beacon in the nearest stationary live eligible vehicle with an empty slot within seven metres. The server fills that slot and removes the ground object. Full or reserved slots cannot accept another beacon.

Server validates remote ownership, action state, distance at interaction, reservation token and supporting surface on placement. One player can hold one reservation. Returning and packing are blocked while a move is reserved. There is no mission-restart persistence.

### Signal Tool rescue map

Home apps remain Jammer Detector, Hacking and Rescue Beacons. Rescue Beacons now displays a map instead of the text list, including in the compact and pinned views. Eligible active beacons have flag symbols; orange indicates the selected beacon, green other eligible beacons, blue the player's position. Click near a beacon symbol in the interactive display to select it. The lower arrow and distance track that beacon. Reopen a pinned tool to change selection or pan/zoom interactively.

Server-filtered records refresh every half second and expire after two seconds without refresh. Packing, destruction or deletion removes the signal. The map draws local UI symbols only, not global mission map markers. It respects the same visibility and range rules as tracking.

### Settings

Configure Addons / Fieldlink / Rescue Beacons, server-enforced:

- Whole-map detection: on by default.
- Limited detection range: 1-40 km, default 10, used only with whole-map detection off.
- Visibility: own side, own side and allies (default), everyone. Allies require mutual friendliness. Deployment assigns current player side.

No terrain, jammer, battery simulation or dynamic indicator lights in this version. The model lenses retain their existing appearance.

### Migration

Removed `fieldlink_beacon_item`, its Arsenal entry, the inventory UI function and handlers, cargo-item supply/removal and item-return code. Remove that classname from saved loadouts and mission cargo definitions, and restart the mission. Do not load an old save containing the retired item. Existing `fieldlink_rescue_beacon` placed objects remain supported. Earlier inventories and model-test flows are obsolete, not fallback paths.

### Validation and test plan

HEMTT compile passed nine PBOs and 145 SQF files. This does not prove runtime behavior. User previously confirmed working arrow/distance tracking; the replacement map and physical-equipment flow require new validation.

- With ACE and without ACE, grab from vanilla/modded vehicles, cancel, confirm, and confirm no Arsenal/inventory beacon item remains.
- Set up, select on map, pin/resize/reopen, pan/zoom and select another beacon. Check side/range filtering, late join and stopped signals.
- Pack then move repeatedly, including after destroying the original vehicle. Cancel and confirm indoors and on terrain.
- Return to empty/full/occupied vehicle slots. Verify no refill after taking a stored beacon.
- Two players attempt grab/move/return concurrently. Test death, unconsciousness, disconnect and vehicle entry during movement/setup/packing. No duplication or stuck reservations.
- Recheck existing jammer detector and hacking app navigation.

Blender masters and export scripts remain in `E:/Arma/Ironburrow Mods/Models/Fieldlink Beacon`. Shadow geometry follows visible closed surfaces rather than enclosing collision boxes.

## 0.1.0.76: Rescue map handset alignment (2026-12-06)

User screenshot showed the map floating outside the handset while tracking controls were correctly placed. Replaced the group-child map with a display-level map explicitly anchored to the handset rectangle. Position follows the group after dragging; full/compact/pinned reconstruction uses the same normalized screen bounds. Selection and drawing handlers remain on that map. Beacon gameplay unchanged.

Arma process absent before build. In-game alignment, dragging, resize, pin/reopen and marker selection need retest. No commit/push; no Git metadata. Build/package evidence follows.

## 0.1.0.77: Rescue map controls and shared tracking (2026-12-06)

Includes build 76 display-space handset anchoring. Added explicit right-mouse drag panning and mouse-wheel zoom to the interactive rescue map, with left-click beacon selection. Cached the anchored rectangle so unchanged geometry does not repeatedly commit map positioning. Pinned HUD remains viewing-only; reopen the Signal Tool for input.

Reviewed multiplayer selection: fieldlink_beacon_selected is client-local and server scan does not reserve or consume beacons. Multiple eligible players/squads can track the same beacon. Movement reservation is separate and only controls physical relocation. Existing server side/allies/everyone visibility rules remain in force. No new tracking exclusivity or squad restrictions.

Runtime pan, zoom, marker clicking, handset drag/resize/pin and two-player shared tracking need confirmation. No commit/push. Build 76 passed and its twelve-file package verified; latest build/package evidence follows.

## 0.1.0.78: Restore native rescue map navigation (2026-12-06)

User reported custom right-drag panning jumped to a map corner and stuck. Latest RPT showed no associated script exception. Removed all custom pan state, MouseMoving, right-button interception and wheel-driven map animations. Native RscMapControl now owns navigation; the remaining left-click observer selects beacon symbols and returns false. Handset anchoring only commits when its rectangle changes. Removed instructional map tooltip at user request.

Runtime pan/zoom and selection still require confirmation; no claim of in-game correction from compilation alone. Arma process absent before build. No commit/push. No copied reference code. Build/package evidence follows.

## 0.1.0.79: Preserve rescue map viewport and scroll-only beacon actions (2026-12-06)

User confirmed navigation works. Interactive map draw now saves centre and scale by terrain; map reconstruction restores them when pinning, reopening or resizing instead of resetting to the initial view. Pinned rendering does not overwrite the saved interactive view. No squad-health or teammate overlays added.

Removed rescue beacon ACE interaction registrations. Vehicle Grab Rescue Beacon and ground Set up/Pack/Move/Return actions now always use the scroll menu, including with ACE loaded. Actions require looking at the target and the existing on-foot/availability checks; server still enforces on-foot operation. Other systems' ACE interactions are unchanged.

Arma process absent before build. Runtime pin/view retention and scroll menu behavior with ACE need confirmation. No commit/push. Build/package evidence follows.

## 0.1.0.80: Same-side rescue beacon activation notification (2026-12-06)

Successful setup sends a single server-originated alert to living players on the deploying side carrying a Signal Tool. Client rechecks side and possession before displaying Rescue beacon deployed and playing an original 1.05-second two-tone triplet. Tool need not be open. Trigger is the transition to broadcasting, not initial ground placement. No scan repetition or historical/JIP replay. Repacking and completing a new setup generates a new activation event. Tracking visibility settings remain separate; this alert is own-side only as requested.

Added beacon_alert.wav, CfgSounds and notification template in the beacon addon. Mono PCM synthesized locally, peak 7208/32767, no third-party audio. Arma process absent before build. Runtime audio level, notification rendering and same-side multiplayer delivery need confirmation. No commit/push. Build/package evidence follows.

### Build 81 corrections

Activation alerts are sound-only, with no popup. Interactive map views are saved before UI transitions and restored after layout. The rescue handset background stays below the map when focus changes. Pin, resize, reopen and focus behavior still require runtime confirmation.

Build 82 uses map-specific positioning to synchronize the dynamic map centre before restoring the viewport. Runtime pin/resize retention remains pending.

## Detection alerts (0.1.0.83)

Carrying a Signal Tool polls eligible beacon signals every half second, including with the screen closed. The server applies the same side and range rules to map records and alerts. A newly detectable activation emits one chime; multiple new signals in one scan are consolidated. Repeated scans do not repeat it. A 50-meter outer buffer retains the heard state at range boundaries; leave that buffer and return within detection range to receive a new alert. A new setup always creates a fresh activation. First detection after joining or acquiring a tool can also alert. Chime gain is raised from 1 to 1.3; no popup. Ownership remains the side of the player who completes setup.
