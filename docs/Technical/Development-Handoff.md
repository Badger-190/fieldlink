# Fieldlink development handoff

## 0.1.0.75: Physical vehicle beacon and selectable rescue map (2026-12-06)

Replaced inventory-item rescue beacons with one-time vehicle equipment slots. Grab Rescue Beacon uses ACE when present, otherwise scroll actions. Server-reserved placement consumes a slot only on confirmation. Packing leaves the original physical beacon; Move Rescue Beacon repositions it and cancel preserves the old location. Return to Vehicle fills a nearby empty stationary vehicle slot. Reservations use owner/token checks, heartbeats and automatic release on invalid players or timeout. Existing deployed beacons remain independent of their original vehicle.

Rescue map replaces the blank/list area and is drawn in full, compact and pinned views. Click eligible beacon symbols in the open tool to select the bearing/distance target. No global map markers or bypass of server side/range filters.

Removed inventory class/Arsenal entry, fnc_inventory.sqf and registration, inventory handlers, cargo-item operations and item-return path. Remove fieldlink_beacon_item from saved loadouts/mission cargo and restart missions; no legacy alias. Existing placed beacon class stays valid. No new folders or third-party code. Source remains without Git metadata; no commit/push. Accepted art/model unchanged.

Validation: HEMTT passed nine PBOs, 145 SQFs, only existing advisory lints. Active source scan found no retired item/inventory callback references. New ACE/vanilla interactions, map input, concurrency and dedicated/JIP behavior need runtime testing; see Rescue-Beacon.md. Package validation follows.


## 0.1.0.72: Vehicle rescue beacon gameplay and Signal Tool home (2026-12-06)

Added the first beacon gameplay implementation in `addons/beacon/functions`: packed Arsenal item, one-time vehicle inventory supply, preview placement using existing radio surface helpers, server-owned ten-second setup/packing lifecycle, side ownership and server-filtered tracking. Automatic supply covers land/air/ship inheritance including modded vehicles when inventory capacity permits. No refill after removal or skipped full inventories. CBA settings authorize whole-map/default or 1-40 km detection and own-side/allies/everyone access.

Signal Tool has Home apps for jammer detection, hacking and rescue beacons, a selectable beacon list, live relative bearing/distance and existing pin/drag/size controls. Existing jammer/puzzle gameplay remains intact. Added mutual exclusion between beacon, booster and jammer placement. Retired model-test actions/display name, retained the existing beacon object identity. Geometry, textures, shadows and spring animation unchanged.

Implementation review includes remote caller ownership checks, server-side eligibility/range filtering, stale-reading expiry and exclusive object operation state to prevent repeated pack returns. Final HEMTT build passed: nine PBOs, 143 SQF files. Package-Build.ps1 checksum-verified all twelve files in Fieldlink-0.1.0.72.zip. Only existing advisory lint messages remain. Arma game process absent before builds, launcher only. In-game, ACE, dedicated-server, modded-vehicle capacity and JIP tests remain pending; see Rescue-Beacon system checklist. No vehicle-mounted broadcast, battery/jamming interaction or dynamic indicator lights. No commit/push; working directory has no Git metadata. Reference material unchanged.


## 0.1.0.71: Vehicle-carried beacon texture pass (2026-12-05)

User selected a vehicle rescue beacon direction and requested the finish look used after extended vehicle storage. Created v06 procedural and baked material revisions with broken edge wear, directional rubbed patches, restrained fitting/seam dust and scuffed rubber. Preserved readable labels and olive/charcoal palette. Reconverted the 4K Arma maps. Earlier v04/v05 masters remain available. Geometry, stationary simulation, spring animation, class identity and corrected surface shadow remain unchanged. No vehicle-specific gameplay or inventory behavior added.

Visual inspection completed on the Blender render. A geometry signature check matched all mesh coordinates and packed/deployed transforms to v05. Arma sun/shade appearance remains a user review step. Export scripts consume v06; editable procedural master includes per-part wear coordinates. No commit/push; source directory has no Git metadata.


Validation completed: HEMTT build finished and Package-Build.ps1 verified all twelve archive files in Fieldlink-0.1.0.71.zip. In-game appearance remains pending user review.

## 0.1.0.70: Beacon self-shadow correction (2026-12-05)

User reported the entire beacon remaining dark. Found that the Shadow Volume was copied from per-bone collision boxes; the root box enclosed the case, handle and front fittings and shadowed visible surfaces. Replaced it with simplified closed visible-surface meshes, inset 0.15 mm, triangulated, flat shaded and material-free. Retained moving-part selections. Collision, materials and animation timing unchanged.

Validation: front/top regression rays hit the old enclosing shell but not the new shadow mesh. Exporter accepted ten LODs; independent MLOD readback retained thirteen moving selections and virtual material paths. HEMTT built nine PBOs/130 SQFs; twelve ZIP files checksum-verified. User closed Arma before rebuild, process absence checked. Sun/shade appearance and animated shadows remain runtime tests. No commit/push; no Git metadata.

## 0.1.0.69: Beacon hardware and solid guard revision (2026-12-05)

User identified plain front-foot screws, a pale rear hinge and severe top-corner fighting in build 68. Created v05 Blender geometry and rebaked 4K textures: front-foot pins now have boolean-cut hex sockets; rear hinge and fasteners use textured dark metal; rubber armor extends beyond the shell with clear thickness. Recalculated outward normals on closed meshes to correct mirrored profile face directions. The prior v04 masters remain preserved. Export and texture-conversion scripts now consume v05. Spring motion and stationary simulation from build 68 remain unchanged; no claim of user acceptance for either yet.

Validation: inspected final Blender render; four guards, two socket pins and rear axle passed manifold, positive-volume, UV and material checks. Exporter accepted ten LODs; independent readback verified thirteen moving selections and virtual paths. HEMTT built nine PBOs and 130 SQFs; package verified twelve files. Arma process absent before work, launcher only. Actual corner flicker, hardware shading and previous stability changes still require runtime tests. No commit or push; no Git metadata present.

## 0.1.0.68: Beacon shading, spring motion and stability (2026-12-05)

User runtime review of build 67 showed excessive metallic shine, pale hardware, slow levitating deployment and bouncing after Zeus placement on asphalt. Changed beacon from movable Thing simulation to stationary House_F/house simulation, retaining animation support. Lowered material specular/gloss and metallic Fresnel response; darkened exposed alloy color without removing baked surface detail. Hardware audit found atlas UV/color data on screws, rear hinge and antenna parts; latest reviewed RPT had no beacon texture/material load errors, so missing-file behavior was not reproduced.

Replaced slow lift/fold/lower with a two-second cycle: brief 13 cm hop, 0.32-second leg snap, settling to the original 7 cm deployed case elevation, and 1.4-second antenna travel. Reverse packs antenna, snaps legs and drops the case. Original Blender art/animation masters preserved; export generator owns this Arma-specific motion.

Validation: exporter accepted all ten LODs; readback verified thirteen moving selections and virtual texture paths. A 201-pose source geometry check found no foot penetration beyond floating-point tolerance. HEMTT passed nine PBOs and 130 SQFs; twelve-file ZIP checksums verified. Runtime matte finish, actual animation and asphalt/indoor stability still need retesting on a freshly placed object. No inventory/broadcasting added. No commit/push; source root is not a Git repository. Arma game process was absent during the build.

## 0.1.0.67: Rescue beacon asset import (2026-12-05)

Added `addons/beacon`, owning the approved custom rescue beacon model, three 4K Arma PAA maps, Super RVMAT, named-part animation and Eden/Zeus model test object. Main owns the new Communications Equipment editor subcategory. The object starts packed and has ten-second deploy/pack animation test actions. No inventory, broadcasting or detector changes are included.

Preserved v04 Blender masters; a separate Arma import scene and repeatable export/conversion scripts live beside the asset in `E:/Arma/Ironburrow Mods/Models/Fieldlink Beacon`. Export uses installed Arma 3 Object Builder 2.5.1 and ImageToPAA. No third-party model geometry imported. Model config approximates Blender easing with staged engine motion; metallic/roughness conversion uses an art-directed specular/gloss approximation.

Validation: all ten LODs accepted by exporter; independent MLOD readback verified thirteen moving selections across mesh LODs and virtual texture paths. HEMTT build passed nine PBOs and 130 SQFs. Package `Fieldlink-0.1.0.67.zip` verified twelve files. Arma was not running during packaging; launcher alone was open. No installed mod files changed. In-game scale, shading, animation direction, feet, collision, LOD transitions and indoor placement are pending. See `docs/Systems/Rescue-Beacon.md` for test steps. No commit or push; this directory has no Git metadata.

User confirmed the preceding jammer placement fix works on the ground and inside buildings.

## 0.1.0.66: Static terminal surface reference placement (2026-12-05)

User demonstrated Zeus release correcting the terminal position. Runtime RPT Arma3_x64_2026-12-05_07-09-16.rpt recorded support ASL z=4.06043 and final world z=8.04732, empty LandContact bounds, and visual bounds extending to z=-3.99149. Build 65's geometry fallback still introduced the oversized model offset.

Reviewed upstream ACE3 master dragging/dropObject, dropObject_carry and common/fixPosition/fixFloating on 2026-12-05. ACE release invokes fixPosition; static/no-gravity objects use setPosASL at the support height. Fieldlink now has jamming-owned moveSnap for both preview and final placement, directly setting ASL to the already validated support and retaining heading/surface normal. No ACE code copied, private API used or new dependency added. Removed the failed contact-LOD option from the booster helper; its original behavior remains. Cancel still restores saved world position. Server placement logging now reports support and final ASL.

Validation: movement lifecycle SQF-VM tests passed with engine boundaries stubbed. After the user closed Arma, normal HEMTT build passed eight PBOs and 130 SQFs. Fieldlink-0.1.0.66.zip contains 11 checksum-verified files. Earlier isolated validation also passed. Actual flat-road and indoor preview/final alignment remain runtime checks. No installed mod replacement, commit or push.

## 0.1.0.65: Jammer contact-based grounding (2026-12-05)

User reported a jammer floating after placement. Latest local RPT did not show a matching script error. Suspected model-dependent visual bounding-box offset, not yet proven in the engine. Jammer preview and final placement now explicitly request LandContact bounds, with physical Geometry fallback if contact bounds are empty. Booster default visual grounding is unchanged. Server logs support ASL, final world position and both bounds on successful jammer placement for further diagnosis.

Validation: HEMTT eight PBOs / 129 SQFs passed. Production snapping helper passed SQF-VM regression with model/transform stubs: oversized visual bounds do not lift the contact-based jammer; empty contact geometry falls back; booster default stays unchanged. Actual Data Terminal contact geometry, preview/final alignment, road and indoor placement remain runtime validation. Build 65 is a candidate fix, not a confirmed resolution. No installed mod replacement, commit or push.

## 0.1.0.64: First-use ownership for plain jammers (2026-12-05)

Plain Eden and directly Zeus-placed jammer objects now register as unclaimed (-2), accessible to any normal player side. The first valid open, move or load operation claims the object for the player side on the server. Valid close/stop/start operations also claim if invoked while unclaimed. Access queries do not claim; rejected placement begins and invalid cargo requests do not claim. Once claimed, existing friendly-side relations and nearby hack grants apply. Cancelling a move retains the claim. Eden modules explicitly set their configured side; Zeus configuration modules explicitly set -1 (locked for everyone). Registration never overwrites either explicit setting. Existing saved ownership is not reset.

Validation: HEMTT passed eight PBOs / 129 SQFs. Production access function passed offline checks for all four unclaimed sides, module locks, owner/enemy and hack grants with engine proximity/friendship stubs. Production movement lifecycle tests passed including first-move ownership, lock contention, owner/token gates, rollback and replay. Multiplayer simultaneous first-use and Eden/Zeus startup ordering remain runtime checks. Native unchanged; no installed mod replacement, commit or push. Workspace lacks Git metadata.

## 0.1.0.63: Reposition jammer crates (2026-12-05)

Added Move jammer to accessible crates. A local closed-terminal preview follows the player, with rebindable Ctrl+Enter confirm, Ctrl+Backspace cancel and Ctrl+Left/Right rotation under Fieldlink Jamming. Uses the accepted booster support/snap helpers for floors, roofs, platforms and slopes. Players judge physical clearance; moving supports do not carry the placed object. Vehicle jammers are excluded.

The server keeps the original jammer object, preserving settings and mission/module references. Beginning movement closes and immediately stops it. A per-object owner/token lock and heartbeat lease prevent concurrent movement and stale requests. Placement stays off and requires a fresh warm-up. Cancel, death, incapacitation, entering a vehicle, changing side or disconnect rolls back to its original position, still off. Existing friendly/hack access gates apply; a valid hack grant is preserved if the mover remains nearby at completion. Preview is local to the mover; the original is hidden during placement.

Validation: HEMTT passed eight PBOs and 129 SQFs. SQF-VM exercised production server lifecycle with engine/network stubs: settings retention, competing requests, owner/token guards, heartbeat, cancel, placement, rejected surface rollback, duplicate completion and expiry all passed. Actual controls, terminal grounding, indoor placement, animation/network visibility and dedicated disconnect recovery require in-game checks. Native code unchanged. No installed mod replacement, commit, push or publication. Workspace has no Git metadata. User confirmed build 62 booster placement works in-game.

## 0.1.0.62: Permissive booster surface placement (2026-12-05)

User accepted 61 placement, requested ACE Fortify-style placement freedom. Inspected upstream ACE3 revision 2f73ba36c9636e98e68a8a7fdebd310971047bcf: fortify deployObject/deployConfirm/canFortify, axisLengths, addDeployHandler, preInit/postInit and GPL-2.0-or-later license. Default Fortify has no blanket clearance/slope veto, uses a local preview and optional custom deploy callbacks; tool, budget and area restrictions belong to its fortification system. No ACE code copied, dependency added, or private API called.

Removed terrain-relative elevation, slope cutoff, object-class support, approach and six-metre mast-ray restrictions. Preview aims ahead along camera direction. Shared client/server helper probes nearby ASL support with GEOM/ROADWAY, accepting raised floors, roofs, decks and slopes. Terrain fallback is bounded to the probe height and does not treat open water as support. Still requires a nearby top-facing support and valid finite coordinates; this deliberately differs from unrestricted floating Fortify placement. Physical clipping/fit is judged using the visible preview. Server ownership, item consumption, replay guards, cleanup and confirm delay remain. Placement on a movable support is world-fixed, not attached to it.

Validation: HEMTT passed eight PBOs / 125 SQFs; SQF-VM production helper with engine query stubs passed terrain, raised roof, bridge over water and slope acceptance, plus malformed/remote/unsupported/underside rejection. Build 62 packaged with 11 checksum-verified entries. Actual engine support queries, rooftop/platform placement, preview/final agreement and multiplayer remain pending. No installed mod replacement, commit, push or publish.


## 0.1.0.61: Booster placement rejection feedback (2026-12-05)

User reported blocked placement everywhere. No conclusive error was present in the latest local RPT. Relaxed the blanket non-null surface-object rejection: low static paving within 0.35 m of terrain is accepted, while moving objects, elevated supports and steep normals remain rejected. Footprint clearance rays now begin above the local terrain height at each sample. Delayed confirmation by 0.1 seconds after deleting the local preview to avoid checking residual geometry in the same frame. Client and server now report the exact failing validation gate. These address plausible failure paths; the reported runtime cause is not yet conclusively identified.

Validation: HEMTT eight addons / 125 SQFs passed. Production surface helper passed SQF-VM checks with engine stubs, including low paving acceptance and elevated support rejection. Build 61 packaged with 11 entries checksum-verified. In-game clear-road placement, slopes and hosted/dedicated confirmation still require testing. No installed mod changes, commit or push.


## 0.1.0.60: Booster placement preview (2026-12-05)

Replaced immediate inventory deployment with a local move/rotate preview, entered through existing ACE Equipment or vanilla deploy action. Default rebindable CBA controls: Ctrl+Enter confirm, Ctrl+Backspace cancel, Ctrl+Left/Right rotate in five-degree steps. Preview follows 2.5 m in front of the player; green/red status indicates server-style surface validity. Death, incapacitation, entering a vehicle, respawn or losing the item cleans up the local preview. Cancellation does not consume an item or create an active booster.

Server confirmation validates owner, inventory, finite coordinates, proximity, dry ground, gentle slope, supporting surface and obstruction rays. Duplicate/stale confirmation IDs are rejected per unit. Only successful placement consumes the item and registers the booster. Preview and final object share visual-base model-to-world grounding, replacing both prior ATL-only and bounding-box-lift approaches. Stationary deployed simulation is disabled. Existing collapse and coverage behavior remains. No ACE carry internal call or new dependency: ACE startCarry is private and claims an already-existing object; both interaction paths use Fieldlink's own preview. Four functions owned by addons/radios; no new addon/folder/native protocol changes.

Validation: HEMTT eight PBOs / 125 SQFs passed. Fieldlink-0.1.0.60.zip packaged with all 11 entries checksum-verified. SQF-VM exercised production surface validation with engine geometry stubs: valid ground, malformed input, remote position, water, elevated player, steep slope, blocked approach/mast, object support and terrain hit. Static review covered preview cleanup, shared snapping and server request replay guard. Actual model grounding, collision queries, ACE/non-ACE controls, cancel/death/vehicle cleanup, item counts and dedicated multiplayer remain in-game tests. Tablet untouched. No commit, push, publish or installed mod replacement.


## 0.1.0.59: Booster deployment height (2026-12-05)

User reported an inventory-deployed antenna floating above the road. Removed the extra model bounding-box lift from radios/boosterServer; deployment retains zero ATL height, heading and terrain-normal alignment. Item consumption, collapse and range behavior are unchanged. Existing deployed objects are not repositioned automatically; collapse and redeploy after updating.

Validation: initial normal build was blocked by a locked .hemttout/build directory; isolated addon compilation passed. After Arma closed, the normal HEMTT build passed eight PBOs / 121 SQFs and Fieldlink-0.1.0.59.zip was packaged with all 11 entries checksum-verified. The DLL and mod.cpp are correctly staged under include/, not missing; the earlier isolated copy omitted that directory. Native code unchanged. In-game ground contact on flat roads and slopes, and collapse/redeploy, remain pending. No installed files replaced, commit, push or publish. Checkout has no Git metadata.


## 0.1.0.58: Approved 4K interface artwork (2026-12-05)

Replaced the six existing PAA assets with the approved rebuilt artwork: radio_152.paa, radio_lr.paa, phone.paa, detector.paa, tool.paa and jammer.paa. Filenames and addon paths are unchanged. Source artwork remains outside the addon tree under ../UI; tablet excluded by request.

Aligned SR/LR physical key and rotary-control hit regions with their source artwork, fitted SR LCD controls within the glass, and preserved the LR 2:1 aspect with a screen-width clamp. Phone square-canvas padding is compensated without stretching the handset; softkeys, rocker and numeric keys match the new faces. Signal Tool detector/hacking and jammer controls already fit their replacement artwork and remain unchanged. No gameplay or native changes.

Validation: all six PAA assets round-tripped through Pal2PacE at 4096 pixels on the long edge with RGBA transparency. Static overlay inspection covered physical buttons, LCDs, detector and jammer wells; hacking content was checked against glass bounds. HEMTT build passed 8 PBOs / 121 SQF files. In-game clicking, text fit at different UI scales, phone/Snake, Signal Tool dragging/minigames and jammer preview remain to be tested. Build output only; no installed-mod replacement, commit, push or publishing. Previous assets and modified layout sources backed up in work/pre-4k-ui-57.zip.


## 0.1.0.57: Zeus placement dispatch and event-awarded intel

Replaced module-local Zeus callbacks and matching module-owner server checks with a placing-curator CuratorObjectPlaced handler. Curator assignment, one-use recognized module instances, target edit permissions and scoped configuration sessions remain enforced. Suppressed the inherited attributes popup; intel editor opens on a scheduled client path; jammer initial UI uses its server snapshot while object-variable replication catches up. Removed obsolete zeus/objectiveZeus functions and registrations, replaced by zeusDispatch/zeusWatch. Dedicated runtime validation is still required; local logs did not conclusively identify the failing gate.

Eden Communication Intel now registers a record-only reward on its module. Sync Configure Jammer or Hackable Relay Tower -> Hacking Event -> Communication Intel; optional triggers remain parallel outputs. Configure Jammer publishes its bound objects for event resolution even without autostart. Matching actor-driven events unlock the record for that exact side; repeats deduplicate and actorless timer/Zeus events award nothing. Zeus retains directly hackable intel objects. Added shared intelAward helper for both paths. Existing Eden direct-object intel missions need rewiring to an event module.

Validation: HEMTT isolated build at work/validation-57 passed 8 PBOs / 121 SQFs. SQF-VM event/reward tests passed jammer and tower module sources, event filtering, optional trigger firing, side isolation and duplicate prevention, with engine class/sync/network boundaries stubbed. After the user confirmed Arma closed, the normal HEMTT build passed (8 PBOs / 121 SQFs) and Fieldlink-0.1.0.57.zip was packaged with all 11 entries verified against source hashes. Dedicated in-game validation remains pending. No commit/push/publish; checkout remains without Git metadata.


## 0.1.0.56: Hacking games and communications objectives

User accepted 55 in-game before this change. Added four Signal Tool games alongside circuit routing: signal tuning, sequence capture, packet routing and timing locks. Server/mission CBA toggles select the random pool; per-game difficulty settings capture on new attempts. Server validates inputs, timing and success. No enabled games means no bypass.

Added Eden Hackable Relay Tower (nearest registered tower within 100 m, opt-in only), Communication Intel and Hacking Event modules; Zeus Tower Toggle and Attach Communication Intel. Tower access uses a networked server-created logic anchor at its base. Shutdown affects all relay traffic; default recovery 10 minutes, bounded 5-120, with optional mission-long lock. Opposing non-allied sides may restore timed shutdowns. Zeus overrides deadlines and deletes its placement module. Intel unlocks per exact side, includes later joins/respawns/reconnects, and uses diary record IDs for updates instead of duplicates. Event module routes filtered outcomes through linked target modules to server trigger conditions, preserving activation/deactivation code and repeat flags. Counters and a CBA server-local event support consuming frameworks without a dependency.

Ownership: all new functions/config remain in addons/jamming. Radios only reads the disabled flag for relay tick and debug markers. New docs/Systems/Hacking.md explains setup, contracts integration and runtime QA; no new addon, native DLL or voice protocol change. References are Bohemia engine documentation; no third-party source copied.

Validation: HEMTT eight addons / 120 SQF scripts passed. SQF-VM: 100 runs of each new game with correct/mistaken/timed inputs; objective checks cover tower timed/permanent/Zeus state, restoration permissions, side intel/JIP/reconnect selection and outcome counters; event routing and queued repeat pulses passed with engine activation stubbed. Prior circuit suite rerun. Harnesses replace unsupported engine/network/time boundaries, not game rules. Actual UI input, Eden/Zeus module execution, linked task activation, real JIP/respawn diaries and dedicated multiplayer remain pending. Native code unchanged. No installed mod changes, commit, push or publishing.


## 0.1.0.55: Configurable circuit hacking

User confirmed the 54 button placement in-game. Added server/mission CBA settings under Fieldlink > Jamming: Hacking grid size (integer 3-6, default 4) and Allow dual outputs (default off). When enabled, each attempt randomly uses one or two exits; both exits must connect. T-junctions are included among circuit tiles. Generation constructs a connected solution before scrambling every tile; already solved starts are rejected. Server validation and handset rendering use each attempt's captured board size and outputs. Existing timer/retry settings are retained. No per-jammer attributes or additional minigame types.

Validation: actual production generator/connection code exercised in SQF-VM for 800 boards across every size and toggle state. All constructed solutions connect, all starts are unsolved, dual disabled never generates two outputs, and removing a second exit prevents success. HEMTT build passed eight addons/105 SQF scripts. Pending in-game: CBA settings propagation, readability/click targets at 6x6, dual-output completion, multiplayer timeout/access. No native changes, installed mod replacement, commit or push.


## 0.1.0.54: Signal Tool action layout

Moved Hack Jammer inside the detector glass and tightened the lower information rows. Begin Hack and Open Jammer Controls now share a central position on idle/result pages, with Back below. During play, Cancel sits below the grid inside the screen. Success hides the stale timer/progress and tile instructions. User confirmed the puzzle was solved normally, not bypassed.

Validation: HEMTT build passed eight addons and 105 SQF scripts. In-game placement at different UI scales remains pending. No native changes. Further requested difficulty options (3x3 through 6x6 grids, T-junctions and optionally randomized one/two outputs) are not implemented in this layout fix. No commit, push or installed mod replacement.


## 0.1.0.53: Restrict Zeus bypass to its configuration panel

Fixed unrestricted player access caused by fnc_access granting every assigned curator access, even outside Zeus. Ordinary access now evaluates proximity, the player's hack grant and the configured friendly side only. Zeus module setup creates a server-owned per-unit target session; only start/stop requests explicitly emitted by that Zeus child panel may use it, and the server checks curator assignment plus exact target. Panel unload clears the session. Client response/tick only admit this privileged panel while Zeus display is present. Normal open/close/load/unload and Signal Tool access never get curator bypass. Side alliances remain intentional (Greenfor/civilian may be allied); No friendly side grants no side access.

Validation: HEMTT build 8 addons / 105 scripts passed. SQF-VM ran the actual access helper with a stubbed distance boundary and verified denial for No friendly side, revoked grants and out-of-range grants, and acceptance of a nearby valid grant. Native/server UI flow and Zeus mode transitions require in-game testing; no native changes. Package verified against build. No installed mod replacement, commit or publish.


## 0.1.0.52: Signal Tool hacking, mobile/Zeus jammers and radio labels

User accepted build 51 destruction, trigger chain, settings restore and detector behavior before this change.

Added within addons/jamming: access/near helpers; server-verified timed circuit game (rotate, connected, puzzle, hackServer, hackTick); handset hackAction/hackDraw UI; Zeus setup; animation wrapper; preInit CBA timing settings. No new addon. Existing Signal Detector item retains its class for saved inventories but display name becomes Fieldlink Signal Tool. Rebindable open key remains Ctrl+Shift+G. Detector tracking retained; nearby HACK JAMMER action replaces screen contents inside the same shell. Expanded 4x4 board uses randomized opposite-edge entry/exit and a guaranteed path, scrambled by several tile rotations. Real server owns board, timeout, target, attempt token, rotations and access grant. There is no client 'success' command. Defaults 15-second time limit / 5-second retry, server/mission settings under Fieldlink > Jamming. Failure/cancel/death/unconsciousness/tool removal/out-of-range ends attempts. Success grants only that player controls while within four meters of the object's bounding box; leaving, death/unconsciousness or target destruction revokes it. Occupied vehicles may be hacked by nearby players on foot; vehicle movement can break proximity. Scan app remains detection only; signal scraping is not implemented.

Eden Configure Jammer accepts crates, LandVehicle, Air and Ship; Friendly access chooses a side and its allies, default no friendly side. Automatic activation / synchronized triggers remain as in 51. Zeus Place / Configure Jammer (scope 1, scopeCurator 2, curatorCanAttach 1) places a crate on ground or configures the selected vehicle/crate using the vanilla placement hover snapshot. Module execution runs only on its owning curator client; server verifies curator identity and module ownership, validates selected editable target and returns the same settings interface. Zeus jammers default no friendly side; curator bypass permits remote configuration. Directional bearing stays world-compass fixed as vehicle moves/turns. Native relay receives current position every tick. Destroyed vehicles stop via periodic server alive checks even if engine ownership changed. Generic registration only admits explicit configured vehicles or jammer crates. No voice protocol/DLL change.

Open/stop/start/close/load/unload all check access. Enemy controls instruct using the Signal Tool. ACE cargo/drag actions on jammer crates are disabled to avoid bypassing locks; Fieldlink's own permission-checked load/unload actions remain available. This deliberately replaces generic ACE transport for this object, not for other cargo. Nobody can restart destroyed equipment. Hostile proximity access is a game mechanic, not a security guarantee against modified clients.

Radio selection names now appear as small cream casing stencils on SR battery housing and LR lower casing; transparent background replaces floating black footer. Selection still changes the name.

Art: addons/jamming/ui/tool.paa is the blank-screen derivative of the existing generated handset; live puzzle controls and circuits are separate. Built-in imagegen used; source image saved to work/signal-tool-blank.png after power-of-two export normalization, runtime physical proportions preserved. Original generated source: C:/Users/salle/.codex/generated_images/01a23609-81bc-7e12-8c93-131e0627f3af/exec-038f25eb-494d-4136-b3e9-a80665d95e31.png. Prompt: preserve the existing olive/rubber handset geometry, FIELDLINK brand, screws and knobs; remove compass and all screen markings, replacing only the display with blank dark charcoal; preserve outside transparency. No third-party art copied. Zeus reference inspection used official Bohemia command documentation and ACE source only to confirm the vanilla placement hover API; no third-party subsystem imported.

Validation: HEMTT build 8 PBOs / 105 SQF scripts. Official SQF-VM scratch runner executes the actual rotate/connected/puzzle source (only include line omitted), plus an independent backtracking solver: 250 boards all solvable, all initially unsolved, all four entry edges represented, >200 unique boards. Known valid path accepted and broken path rejected. Two informational HEMTT style hints remain (quoted Eden default expression and explicit last-array index retained for VM/engine compatibility); no warnings/errors. Packed config/assets/functions checked before packaging. Full native suite was not rerun because native source and DLL are unchanged.

Pending in-game/dedicated tests: hack clicks/timeout/retry, close/leave/unconscious cancel, ally versus enemy access, access expiry, concurrent hackers and JIP; ACE transport cannot bypass; Zeus ground and hovered occupied vehicle setup/configuration; moving vehicle direction/range/destruction; Eden friendly side/trigger behavior; handset UI at small and large UI sizes, and radio identity stencil positions. No commit, push, workshop publish or installed mod replacement.


## 0.1.0.51: Destructible jammers, Eden setup, persistent controls

Jammer config overrides vanilla Data Terminal DestructNo with DestructBuilding, armor 30. Central server registration attaches a Killed handler that clears active/open state and immediately sends zero warm-up to the native relay; periodic alive checks remain. Destroyed jammers cannot open/load/start or be restarted by modules. Native DLL unchanged.

Removed the detector scroll-wheel action entirely; the rebindable Open / move signal detector key remains (Ctrl+Shift+G default). Audit found no equivalent radio/phone open scroll actions. Jammer open/close/cargo and booster deploy/collapse actions are not keybind duplicates and remain.

New Eden-only Configure Jammer module (scopeCurator 0) under Fieldlink, implemented wholly in addons/jamming; module category lives in addons/main/categories.hpp. Sync one module to one or more Fieldlink jammer crates. Set mode, range in km, bearing, channel bounds, and Automatic activation. Default is 5 km omni, full band, automatic. Automatic on with no trigger starts the normal 30-second warm-up at mission launch. A trigger synchronized to the MODULE gates activation; any active synchronized trigger starts, all inactive stops. Repeated triggers can reactivate; manual stop remains stopped until the next trigger edge. Automatic off only applies initial settings. Settings are validated server-side; invalid values log and leave crates at their normal state. Destroyed crates never restart. Loaded crates do not start until a later eligible activation. No Zeus module and no new CBA settings.

The open response now includes a server snapshot. UI load explicitly passes its display to preview instead of depending on findDisplay during onLoad; active controls are hydrated from authoritative state on tick. Slider updates are guarded against event recursion. Mode, channel bounds, bearing, range and preset highlighting now use the same saved state as map coverage.

Validation: HEMTT builds eight addons/93 SQF scripts. Packed config checks cover module attributes, scope, damage configuration and registered functions. In-game tests required: explosion kills active jammer and clears reception interference; active panel reopen retains values; Eden mission-start/trigger/deactivation/repeat and dedicated/JIP behavior. No commit, push or installed mod changes.


## 0.1.0.50: Detector message placement and facing-relative arrow

Jammer Nearby now uses centered text beneath Signal Detected, above the compass, replacing the hidden bearing row while within 50 meters. Arrow rotation subtracts player facing every frame after world-bearing interpolation, so straight ahead points upward and turning immediately changes guidance. Numeric bearing remains an absolute compass bearing. Updated stale inventory description and guidance text. Dragging was confirmed working by the user in 49.

Validation: HEMTT build checked; runtime message alignment and turning guidance pending. Arma was running, so no package or installed files were updated. DLL unchanged.


## 0.1.0.49: Live detector tracking and dragging

Replaced static-header mouse handling with display hit testing and per-frame mouse tracking. Drag the header in the interaction dialog; pinned HUD remains click-through. Server scans now refresh every 0.5 seconds (0.4-second request limit), return unrounded bearing and a nearby flag, and expire after two seconds. Arrow interpolates using shortest angular distance each frame. Within 50 meters of the detected active jammer, bearing and arrow hide and Jammer Nearby gently pulses. No jammer coordinates are exposed by scan responses. Radio interference and DLL unchanged.

Validation: HEMTT build passes eight addons and 90 scripts. In-game drag, pin/resize persistence, bearing wraparound and the 50-meter transition still need testing.


## Current change set: 0.1.0.48

Corrects the visual-only prototype delivery: `addons/jamming/ui` now owns two approved-concept-derived PAA assets; the authoring PNGs remain in work/jammer-art-source.png and work/detector-art-source.png. Built-in image generation edited the original concepts to remove baked UI values; no third-party artwork was imported. Export normalization produces power-of-two textures while live controls preserve the original 3:2 and 2:3 display aspect ratios. PNG sources are excluded from PBOs; jammer DXT1 and detector DXT5 textures are consumed directly by the UI.

Jammer controls now sit on the olive terminal frame, with cream labels, amber selected presets/directions, green initiate button, styled edits, and a range slider synchronized with the numeric input. Detector uses the rugged handset shell and fixed compass, live bearing pointer, signal status and ten-segment strength meter in both sizes; dragging and pinning remain available. Map circle and triangle interiors now have translucent amber fill without changing propagation geometry.

Validation: HEMTT checks passed; a browser-rendered layout reference was inspected for alignment and readability. This is not an Arma screenshot. No native code or audio routing changed, so the existing native regression result remains applicable. Runtime font/UI-scale behavior and map rendering need an in-game check.

## Previous change set: 0.1.0.47

Fieldlink project, not Zero Hour. This directory is not a Git repository; no branch, commit, push or deployment was made. The root AGENTS.md contains unrelated Zero Hour project directions; shared macro/addon and validation conventions were followed where applicable.

New `addons/jamming` owns the Data Terminal crate, detector item, server-authorized actions and state, native-state bridge, control screen, private map preview, inventory detector overlay and vehicle transport. Existing `addons/voice/native` owns actual audio routing and the standalone jammer geometry helper. Shared range constants stay in `addons/main/script_macros.hpp`. No macros were added outside main. No CBA settings were added; the detector has a rebindable Ctrl+Shift+G control.

Radio bands are disjoint: SR 1000ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã¢â‚¬Å“5120, LR/vehicle 300ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã¢â‚¬Å“999 in internal tenths. SQF input, server validation, saved-state normalization, tooltips and trusted native profile limits agree. Defaults remain valid.

Jammer server bridge carries bounded channel interval, location, range, bearing, directional flag and warmup fraction. Only server game state sets interference. Native jammers expire after three seconds without refresh; stopped/deleted/loaded objects send zero warmup. Circle/triangle segment intersections apply to radio routes, including frozen debug sources and every tower leg. Directional perpendicular tolerance is 15 degrees with a 5-degree transition. Tower cache includes channel and clears on jammer updates. Clean relaying cannot regenerate a fully jammed hop; alternate unjammed paths still work.

Detector scans are rate-limited server-side, require the inventory item and communication-control permission, and return only rounded bearing, strength and timestamp. No jammer object/coordinate directory is sent by scan responses. UI stays pinned via RscTitles and supports dragging/resizing through its interaction dialog. Server validates crate proximity, inventory, range, channels, ownership and cargo state. UI-only close does not stop; physical close does.

Base-game reference only: installed `props_f_exp_a.pbo`, Military/Equipment config and BIS DataTerminalAnimate verified the correct `A3_Props_F_Exp_A_Military_Equipment` dependency and animation sources. MineDetector config supplied the placeholder item model. No Abyssal-Tools or other third-party source was modified/imported. Game assets are referenced, not redistributed.

Validation: native test suite passed without microphone access; HEMTT built 8 PBOs / 90 SQF scripts; Package-Build verified 11 files. Package `.hemttout/Fieldlink-0.1.0.47.zip`, copied to the Codex outputs folder with a test guide. Arma and dedicated-server processes were absent before staging/build. In-game UI/animation/cargo/JIP and multiplayer acceptance remain pending.

Known prototype choices: no animated in-hand detector; direct/tower paths use agreed geometric interference, not physical RF simulation; default Data Terminal shell retained; settings edits require stopping active jamming; one built-in jammer cargo slot per car/aircraft/boat. No entry alerts, global jammer map markers, or changes to proximity/intercom/phone routing.


## 0.1.0.73: Direct vehicle inventory beacon unloading (2026-12-06)

Added Deploy rescue beacon inside the normal inventory when the beacon in vehicle cargo is selected. Server validates player ownership, consciousness, on-foot status, proximity, stationary live vehicle, available cargo and supporting surface/clearance. Removes one item and creates a packed, inactive beacon beside the player on the outward side of the vehicle. Walk over and set up separately to broadcast. Failed placement keeps the item in cargo. Personal inventory selections clear the action. No forced transfer through player inventory.

First HEMTT build passed; final packaging evidence follows. Runtime inventory selection, ACE, simultaneous requests and vehicle-size placement need testing. No commit/push, no Git metadata. Existing source references were read only; no third-party code copied. Bohemia documentation confirmed InventoryOpened, inventory control IDs and global negative-count cargo removal.

Validation: final HEMTT build passed (nine PBOs, 144 SQF files); Package-Build.ps1 verified all twelve files in Fieldlink-0.1.0.73.zip. In-game validation pending. Documentation references: https://community.bistudio.com/wiki/Arma_3:_Inventory_IDC_List and https://community.bohemia.net/wiki/addItemCargoGlobal .


## 0.1.0.74: Beacon inventory callback and scan isolation (2026-12-06)

User screenshot and latest game RPT confirmed repeated Type Array errors at fnc_inventory line 4. The bare call inherited the CBA per-frame handler arguments instead of an action string. Tick now passes explicit tick/empty-data arguments; inventory params declare types. Moved rescue polling into a separate client per-frame handler, independent of inventory UI failures. User also reported broadcasting with an empty rescue list; this fix addresses the shared callback interruption, but tracking recovery still needs runtime confirmation. Arma process absence verified after user closed it.

No changes to side/range rules or geometry. No commit/push. Build/package verification follows; retest opening inventory, selecting/unloading the beacon, setup, rescue listing and tracking.

Validation: HEMTT build passed with nine PBOs and 144 SQF files; all twelve Fieldlink-0.1.0.74.zip files checksum-verified. Only existing advisory lints. Runtime retest pending.


Package validation: all twelve files in Fieldlink-0.1.0.75.zip checksum-verified. Retired fnc_inventory.sqf absent from the rebuilt beacon PBO. Runtime tests remain pending.


## 0.1.0.76: Rescue map handset alignment (2026-12-06)

User screenshot showed the map floating outside the handset while tracking controls were correctly placed. Replaced the group-child map with a display-level map explicitly anchored to the handset rectangle. Position follows the group after dragging; full/compact/pinned reconstruction uses the same normalized screen bounds. Selection and drawing handlers remain on that map. Beacon gameplay unchanged.

Arma process absent before build. In-game alignment, dragging, resize, pin/reopen and marker selection need retest. No commit/push; no Git metadata. Build/package evidence follows.

## 0.1.0.77: Rescue map controls and shared tracking (2026-12-06)

Includes build 76 display-space handset anchoring. Added explicit right-mouse drag panning and mouse-wheel zoom to the interactive rescue map, with left-click beacon selection. Cached the anchored rectangle so unchanged geometry does not repeatedly commit map positioning. Pinned HUD remains viewing-only; reopen the Signal Tool for input.

Reviewed multiplayer selection: fieldlink_beacon_selected is client-local and server scan does not reserve or consume beacons. Multiple eligible players/squads can track the same beacon. Movement reservation is separate and only controls physical relocation. Existing server side/allies/everyone visibility rules remain in force. No new tracking exclusivity or squad restrictions.

Runtime pan, zoom, marker clicking, handset drag/resize/pin and two-player shared tracking need confirmation. No commit/push. Build 76 passed and its twelve-file package verified; latest build/package evidence follows.

Validation: HEMTT passed nine PBOs/145 SQFs, and all twelve files in Fieldlink-0.1.0.77.zip passed checksum verification. Runtime confirmation remains pending.


## 0.1.0.78: Restore native rescue map navigation (2026-12-06)

User reported custom right-drag panning jumped to a map corner and stuck. Latest RPT showed no associated script exception. Removed all custom pan state, MouseMoving, right-button interception and wheel-driven map animations. Native RscMapControl now owns navigation; the remaining left-click observer selects beacon symbols and returns false. Handset anchoring only commits when its rectangle changes. Removed instructional map tooltip at user request.

Runtime pan/zoom and selection still require confirmation; no claim of in-game correction from compilation alone. Arma process absent before build. No commit/push. No copied reference code. Build/package evidence follows.

Validation: HEMTT passed nine PBOs/145 SQFs and all twelve files in Fieldlink-0.1.0.78.zip passed package checksum verification. Runtime navigation remains pending.


## 0.1.0.79: Preserve rescue map viewport and scroll-only beacon actions (2026-12-06)

User confirmed navigation works. Interactive map draw now saves centre and scale by terrain; map reconstruction restores them when pinning, reopening or resizing instead of resetting to the initial view. Pinned rendering does not overwrite the saved interactive view. No squad-health or teammate overlays added.

Removed rescue beacon ACE interaction registrations. Vehicle Grab Rescue Beacon and ground Set up/Pack/Move/Return actions now always use the scroll menu, including with ACE loaded. Actions require looking at the target and the existing on-foot/availability checks; server still enforces on-foot operation. Other systems' ACE interactions are unchanged.

Arma process absent before build. Runtime pin/view retention and scroll menu behavior with ACE need confirmation. No commit/push. Build/package evidence follows.

Validation: HEMTT passed nine PBOs/145 SQFs, all twelve files in Fieldlink-0.1.0.79.zip checksum-verified. Runtime pinning and scroll interaction tests pending.


## 0.1.0.80: Same-side rescue beacon activation notification (2026-12-06)

Successful setup sends a single server-originated alert to living players on the deploying side carrying a Signal Tool. Client rechecks side and possession before displaying Rescue beacon deployed and playing an original 1.05-second two-tone triplet. Tool need not be open. Trigger is the transition to broadcasting, not initial ground placement. No scan repetition or historical/JIP replay. Repacking and completing a new setup generates a new activation event. Tracking visibility settings remain separate; this alert is own-side only as requested.

Added beacon_alert.wav, CfgSounds and notification template in the beacon addon. Mono PCM synthesized locally, peak 7208/32767, no third-party audio. Arma process absent before build. Runtime audio level, notification rendering and same-side multiplayer delivery need confirmation. No commit/push. Build/package evidence follows.

Validation: HEMTT passed nine PBOs/145 SQFs, and all twelve files in Fieldlink-0.1.0.80.zip passed checksum verification. Runtime notification/audio delivery remains pending.


## 0.1.0.81: Rescue map focus, viewport and faster setup (2026-12-06)

Changed rescue map persistence to cache a settled interactive projection and save it explicitly before pinning, resizing, closing or switching apps. Restore runs after the new map has its final rectangle. The rescue handset background is now a separate display control below the transparent controls group, preventing group focus from raising the opaque case over the map. Native pan and zoom remain unchanged.

Setup now takes three seconds total, including the existing animation. Packing still takes ten seconds and stops broadcasting immediately. Removed the deployment popup and its notification template; the same-side Signal Tool chime remains.

Validation: HEMTT completed nine PBOs and 146 SQF files. Runtime checks pending: pan to a chosen location, pin/reopen/resize and verify centre and zoom; click the handset outside the map and verify it remains visible; check three-second setup and sound-only alerts. No commit or push.

Package validation: all twelve files in Fieldlink-0.1.0.81.zip passed checksum verification. Runtime tests remain pending.


## 0.1.0.82: Recalculate dynamic rescue map centre (2026-12-06)

User confirmed the map visibility correction, but pinning and resizing still offset the view. Replaced generic ctrlSetPosition/ctrlCommit map placement with ctrlMapSetPosition at creation and handset movement, and synchronize the internal centre before restoring the saved view. Cleared any queued map animations before restoration. Bohemia documents this exact dynamic CT_MAP offset and workaround: https://community.bistudio.com/wiki/ctrlMapAnimAdd . No reference code imported.

Runtime pin/resize centre retention still requires confirmation. Preserve build 81 three-second setup, beep-only alerts and focus layering. No Git metadata in this checkout; no commit/push.

Validation: HEMTT passed nine PBOs and 146 SQFs; all twelve package files checksum-verified. In-game pin/resize testing remains pending.


## 0.1.0.83: Hacking target picker and beacon detection alerts (2026-12-06)

Added an explicit nearby hacking list with stable local type/number labels and a selected-object world marker. Friendly/allied-access, unclaimed and already-unlocked jammers are excluded. No side labels. Selection is tied to its object and never falls back. Shared eligibility checks enforce five-meter bounding-box range for listing, starting, continuing and completing hacks. Tower anchors now replicate the actual tower origin, orientation and bounds; they no longer use a six-meter center radius. Existing minigames are unchanged. New functions remain in jamming/functions: hackEligible, hackTargets and hackLabel.

Replaced setup-only alert broadcasts with server-filtered newly detectable signal alerts. Polling runs while carrying a Signal Tool even with its screen closed. Per-player activation tracking suppresses duplicates; a 50-meter exit buffer avoids range-edge spam. New deployments, entering range and first detection after joining/acquiring a tool may chime. Alerts follow the visibility setting, including allies/everyone when configured. Gain raised to 1.3; popup remains absent. Removed the obsolete deployed-alert path. Three-second setup and the user-confirmed build 82 map correction remain.

Ownership audit: plain jammers initialize unclaimed (-2) and first valid open/load/start/move claims on the server with public replication. Eden module ownership and Zeus module locking remain explicit. Beacon setup assigns the deploying player's side; scans filter side/allies/everyone on the server. Multiplayer enforcement is source-reviewed, not runtime-proven.

Pending runtime: two adjacent hostile jammers plus a friendly one; select and identify each; walk past five meters; large rotated tower and intel target edges; complete each objective; dedicated/JIP permissions; closed-tool range entry, boundary movement, new activation and sound level. No Git metadata, commit, push or publishing.

Validation: HEMTT passed nine PBOs and 149 SQFs with four pre-existing lint advisories. Offline geometry and alert-state acceptance cases passed (not Arma execution). All twelve files in Fieldlink-0.1.0.83.zip checksum-verified. Runtime testing remains pending.


## 0.1.0.84: Variable timing locks (2026-12-06)

User reports the existing systems passed testing with other players, superseding the prior general runtime-pending status. Added variation to timing locks only: each attempt starts with a random sweep speed and target position. After each successful nonfinal lock, both change to different values. The bar travels smoothly back and forth; one-way travel takes 1.8, 2.4 or 3 seconds. Zones occupy left, middle or right positions and remain stationary during each lock. Existing window width, required locks and shared timer remain authoritative. Server chooses round state and evaluates hits; client renders the same triangular motion. No audio-intel, personal-beacon or tablet implementation in this change.

Validation: HEMTT passed nine PBOs/149 SQFs. SQF-VM executed current production create/step bodies: 1,800 successful locks across both sweep directions and minimum/default/maximum window widths, plus 300 rejected misses; round speed/position variation and track bounds checked. Test runner exited zero. Timing UI and network-latency feel need in-game confirmation. No commit/push.

## 0.1.0.85: Preparation countdown and mistake allowances (2026-12-06)

All five hacking puzzles now have a server-owned three-second preparation period. The attempt deadline includes the preparation period, the displayed time is capped at the full configured duration, and input/automatic progression is blocked before start. Puzzle contents stay hidden until the countdown completes; cancellation and eligibility checks remain active throughout.

Added separate server-enforced CBA sliders under Fieldlink / Jamming for sequence capture, packet routing and timing-lock mistakes allowed, each 0-3, default 0. Settings are snapshotted per attempt. Zero fails on the first mistake; three permits three mistakes and fails on the fourth. A recoverable error leaves progress unchanged: sequence retries its current input, packet retries the current packet with a fresh travel interval, timing restarts the current sweep. The overall deadline never extends. The tool shows remaining mistakes. Timeout remains terminal.

Sequence playback disables its input pads and uses separate amber indicator strips so hover cannot impersonate a sequence flash. Existing circuit, tuning and timing-lock difficulty controls remain. No audio-intel, tablet or personal-beacon changes.

Validation: SQF-VM production create/step bodies passed 30 mistake-budget boundary checks across all three games and allowances, plus the 1,800-lock/300-miss timing regression. Initial build caught a missing switch terminator, corrected before final validation. Countdown dispatch/UI guards source-reviewed; real input, packet retry pacing, sequence visibility and multiplayer timing require in-game checks. Restart the mission for the new attempt-state layout. No commit/push.

Final validation: HEMTT passed nine PBOs and 149 SQFs. All twelve files in Fieldlink-0.1.0.85.zip checksum-verified. In-game confirmation remains pending.


## 0.1.0.86: Smooth timing sweeps and stationary intel objects (2026-12-06)

User confirmed countdowns and mistake allowances working. Timing-lock rendering and hit validation now share timingPosition: sinusoidal phase modulation plus eased reversals create continuous speed-ups/slow-downs within a sweep. Server-selected modulation changes between successful locks; target zone stays stationary per lock. Existing cycle choices, window size, countdown and mistake allowances remain. New helper stays in jamming/functions.

Following the user's tested/preferred approach, attaching Communication Intel to a physical target now calls enableSimulationGlobal false on the server. Reward-only module logic exits before this change. Signal Tool hacking stays script-driven and does not require simulation. No removal of arbitrary actions or cargo contents, and no collision geometry replacement. Objects remain frozen after intel recovery. This also freezes a vehicle used as a physical intel target. The engine/ACE pickup, inventory and collision behavior still needs runtime confirmation for each target type; simulation disabling is not claimed to block every third-party interaction.

Validation: production SQF-VM mistake checks passed all 30 budget cases. Timing checks sample the shared trajectory and accept 180 locks in both directions at three window widths, plus 30 misses. In-game movement feel and laptop/crate/table collision, pickup and inventory with ACE remain pending. User-authorized scope excludes audio intel, personal beacon and tablet. No commit/push.

Final validation: HEMTT passed nine PBOs/150 SQFs, and all twelve package files passed checksum verification. Runtime checks remain pending.


## 0.1.0.87: Restore direct Eden intel attachment (2026-12-06)

User found a synced Eden laptop absent from hacking while Zeus attachment worked. Source review found the Communication Intel module only registered its own reward record after the earlier event-reward change. Restored registration of directly synchronized physical targets using the same intelRegister path as Zeus, including simulation disabling and public hacking-target registration. Logic modules, triggers and units are excluded; intelRegister retains jammer/tower exclusions. Event-only reward registration remains unchanged. Updated Eden description/sync hints to document both workflows.

Validation: source paths reviewed for direct-object versus event-module synchronization. Runtime confirmation still required in a restarted mission: direct laptop hack, same-side diary award, event-only rewards and Zeus attachment. No commit/push.

Validation: HEMTT passed nine PBOs/150 SQFs; all twelve package files checksum-verified. Eden runtime retest pending.



## 0.1.0.88: Audio Communication Intel (2026-12-06)

User confirmed build 87 restored Eden hacking. Added optional mission audio to Communication Intel, with finder-only autoplay on the first unlock for that side. Existing side-wide diary delivery includes Play recording and Stop controls; replay requests are checked against the requesting player's current side on the server and play locally. Joiners/respawns receive the entry without autoplay. Text-only records and event-module rewards remain supported.

Eden Audio recording selector enumerates mission OGG/WAV/WSS files and saves its catalogue in the module. Zeus offers that catalogue, mission CfgSounds paths and FieldlinkIntelAudioFiles[], plus a mission-relative path field. For packed multiplayer missions, open/accept an Eden Communication Intel module after adding files, or supply the optional manifest. Runtime folder enumeration is not assumed. Shared required Arma version is now 2.22 for the Eden mission-file enumeration API.

Zeus Record transmission/Stop captures up to 30 seconds from the configured Fieldlink microphone. Explicit capture suppresses that client's live voice transmission while recording. Bounded 16 kHz, 8-bit mono chunks are uploaded through authenticated curator/session requests and retained on the server for the running mission. Playback uses the existing radio filter in the native mixer, privately. Recordings require the updated DLL and a working Fieldlink voice audio session, and are not exported to the mission folder or persisted across a mission/server restart. Existing mission audio files retain their authored sound; they are not automatically radio-filtered.

Ownership: SQF intel data, authoring and diary playback stay in addons/jamming/functions; native capture/PCM playback remains in addons/voice/native/intel_audio.hpp and fieldlink.cc. No new folders. No protocol packet layout changes. No tablet or personal-beacon work. No Git metadata, commit, push or publishing.

Validation: native regression suite passed, including new synthetic recording opt-in, duration cap, chunk bounds/order/encoding, filtered output and stop tests. No microphone was opened by tests. SQF-VM passed 11 production mission-path validation cases. HEMTT/package results are recorded below. Pending Arma checks: Eden selector and saved catalogue; packed-mission Zeus selection; microphone capture/upload; finder-only autoplay, same-side private replay, enemy denial, late join/respawn, event rewards and stop/replacement behavior.

Final validation: HEMTT build exited zero, compiled 156 SQFs and built nine PBOs. Package-Build verified all twelve files in Fieldlink-0.1.0.88.zip. Native DLL is included; restart Arma to load it. No in-game test was performed.


## 0.1.0.89: Movable phone and 152 panels (2026-12-07)

Added casing drag regions to the phone and 152 interfaces. A shared main/functions/panelDrag helper captures root-control positions and applies one offset to the shell, labels, keypad, editing controls and phone game cells. Visible handset bounds are clamped to the viewport; transparent texture margins are excluded. Positions are stored separately in uiNamespace and reused when reopening while Arma remains open. Normalized offsets tolerate screen-size changes. LR layout exits before the 152 hook. No phone pin/HUD added, as optional in the request.

New folder addons/main/functions owns the shared panel-positioning helper. Phone and short_range retain their layouts and input behavior. No radio state/network/native changes. User confirmed mission-file audio intel and Zeus recording in build 88; multiplayer audio verification remains pending.

Radio presets were inspected and planned only. Current radios have primary/additional frequencies, separate protection toggles and four-digit codes, volume, ear selection and speaker state. Proposed named entries apply frequency/code/protection to either PRI or ADD of the selected radio through existing server validation. Separate SR (100.0-512.0) and LR (30.0-99.9) banks avoid invalid tuning. Personal saved entries and mission-authored net plans are proposed, not implemented or enabled.

Pending runtime: drag each device by its upper casing, release and use every input, close/reopen, drag to screen edges, change UI scale, switch between two 152 radios, and phone directory/call/Snake. No Git metadata, commit, push or publishing.

Validation: final HEMTT build exited zero, compiled 157 SQFs and built nine PBOs. Fieldlink-0.1.0.89.zip contains twelve checksum-verified files. Dragging and control alignment still require in-game confirmation.


## 0.1.0.90: Mission radio programmer (2026-12-07)

Implemented a Radio Net Plan Eden module with ten initial blank rows and Add Channel, up to 128 mission presets. Names, frequencies and optional four-digit codes are validated; frequency automatically chooses 152 short range or LR-20 long range. Audience filtering defaults to Everyone. Configure Radio Presets lets Zeus change the plan during the mission with revision conflict checks.

The compatible radio opens a hideable programmer using the approved blank Signal Tool shell. Six entries per page provide PRI and ADD assignment. Server validation checks radio ownership, audience, frequency band and catalogue revision. Assignment preserves the other slot and unrelated radio settings. The catalogue omits codes; the existing radio CODE editor remains unchanged. This is not a cryptographic secrecy feature.

Ownership: all preset behavior and programmer artwork live in addons/radios. The new ui folder contains a byte-identical copy of addons/jamming/ui/detector.paa to avoid a circular dependency. No new inventory item or Signal Tool apps are granted. Existing movable phone/152 support remains in place.

Validation: HEMTT check and full build completed with six existing advisory lint messages. SQF-VM passed 20 validation cases, band boundaries, leading-zero codes, both slot assignments, preservation of unrelated state and wrong-band rejection. Programmer/source artwork SHA256 matches. Runtime validation remains pending for Eden custom attributes, UI placement/dragging, Zeus edits, concurrent curators, side filtering, dedicated server and JIP. See ../Systems/Radio-Presets.md. No Git metadata exists here; nothing committed, pushed or published.

Packaging: Package-Build.ps1 verified all twelve archive entries by SHA256 in .hemttout/Fieldlink-0.1.0.90.zip.


## 0.1.0.91: Programmer layout corrections (2026-12-07)

Centered the Eden table headings above their individual input columns. Replaced the programmer texture with the actual blank jamming/ui/tool.paa shell; build 90 incorrectly used detector.paa with a baked compass. Moved radio identity labels onto the green 152 and LR-20 displays, using dark text. Moved the LR programmer toggle to the vacant right-hand handset area with a smaller label sized for that space. Radio state and preset handling are unchanged.

Validation: HEMTT build and archive verification recorded below. In-game checking of text fit at different UI scales, especially the compact 152 identity and LR toggle, remains pending. No Git metadata, commits, pushes or publishing.

Final validation: HEMTT exited zero, compiled 167 SQF files and built nine PBOs with six existing advisories. Package-Build.ps1 checksum-verified all twelve files in Fieldlink-0.1.0.91.zip. Programmer texture hash matches tool.paa.


## 0.1.0.92: Server regression isolation and diagnostics (2026-12-07)

Moved programmer drawing and curator preset hooks out of the radio heartbeat into a separate radios/uiTick handler. The radio heartbeat now matches archived build 89 apart from transition-only native bridge logging. This isolates UI work from transmission; the root cause of the reported PTT failure is not yet established. Logs record selected class, active state, PTT slot, policy, dialog state and native command result, without channel codes.

Beacon scan replies now include diagnostic booleans for active beacons already visible to the requesting side. Client RPT logs changes in detected count and checks for alive, hidden, detached, not cargo and in range. No detection rules or popup behavior changed. This is a diagnostic test build, not a confirmed fix for beacon exclusion.

Evidence: restored archives 88, 89 and 91 contain identical DLL SHA256 638ef9be117b736482827f9b444eab05d810c2d81755ec9078a003172b784ab4. Build 89 and 91 beacon server/tick/register/response/init/preInit sources and intelRegister are byte-identical. Client runtime diagnostics showed all four PTT flags registered, both radio state arrays length ten, and communication allowed. One scan had an active WEST beacon 22 m away, a WEST player carrying the Signal Tool, current server replies and zero results. Both sampled intel objects reported simulationEnabled false, including Zeus Item_Laptop_Unfolded. Thus no speculative intel change was applied.

HEMTT build exited zero: 168 SQFs, nine PBOs, six existing advisory lints. No Arma game process was running. Pending dedicated-server test: use this build on server and clients, press PTT with radio closed and after opening/closing programmer, activate a nearby friendly beacon while carrying the Signal Tool, then inspect client RPT for Fieldlink radio bridge and Fieldlink beacon scan. No console script needed. No Git metadata, commit, push or publication.

Packaging: all twelve archive entries checksum-verified in Fieldlink-0.1.0.92.zip. Static comparison confirmed the transmit loop matches build 89 after removing diagnostic logging.


## 0.1.0.93: Radio settings initialization repair (2026-12-07)

Runtime evidence from build 92 identified ERROR Invalid radio state for every native radio heartbeat, including active PRI/ADD presses. A literal radio2 command returned OK in the same running client. The follow-up state dump showed valid default radio arrays and fieldlink_radios_voiceEffects UNDEFINED. This identifies a missing command field, not failed keybinds or voice connectivity.

Changed radios and beacon CBA setting registration from engine CfgFunctions preInit execution to Extended_PreInit_EventHandlers, matching the working voice/jamming pattern. Removed the obsolete engine preInit registrations and declared cba_settings/cba_xeh dependencies explicitly where used. Radio serialization reads the effects preference with a typed true fallback, so a missing or malformed preference cannot suppress transmission. Existing user false values remain false. No native DLL change or new setting.

Beacon settings used the same engine preInit path, so its lifecycle is corrected too. This is a plausible explanation for missing scan settings but beacon runtime recovery remains unconfirmed. Existing side/range filters are preserved. Build 92 diagnostics and separate UI handler remain for server verification. Intel behavior is unchanged because sampled objects reported simulation disabled.

Validation: packaged DLL independently reproduced Invalid radio state with an absent/any effects field and accepted twelve valid SR/LR, PRI/ADD/idle and effects on/off commands. Static checks confirm one CBA pre-init registration per addon with no engine preInit execution. HEMTT exited zero, compiled 168 SQFs and built nine PBOs with six existing advisories. Arma closed before build. Pending: dedicated server plus clients on build 93, PTT on both radios, voice-processing toggle, beacon detection/chime, JIP and mission restart. No Git metadata, commit, push or publishing.

Package validation: all twelve files checksum-verified in Fieldlink-0.1.0.93.zip.


## 0.1.0.94: Physical intel interaction protection (2026-12-07)

User confirmed radio PTT works after build 93. Added jamming-owned intelProtect and intelProtectTick to enforce local interaction restrictions for objects whose replicated hacking kind is intel. Server registration immediately applies protection locally; a quarter-second handler applies it on all machines, including late joiners and future Zeus attachments. Scripted addActions are removed, engine inventory access is locked, and ACE dragging/carrying/cargo-load flags are disabled. Optional ACE condition registration rejects interactions targeting intel without replacing other registered conditions or requiring ACE. An InventoryOpened guard prevents access and closes a previously opened container when it becomes intel; respawned player objects get their own handler.

Simulation remains disabled globally. No hide, collision disable, cargo deletion, object replacement or deletion was added. Signal Tool eligibility/server hacking paths remain unchanged and do not use the ACE condition. Reward-only intel module logic and unrelated objects are excluded. Protection persists after intel recovery; there is no unlock-to-loot behavior. Actions added by other scripts are removed on the next 0.25-second pass. This is normal interaction protection, not a barrier against arbitrary mission scripts deleting or moving objects.

Validation: HEMTT exited zero, compiled 170 SQFs, built nine PBOs, six existing advisory lints. Inspected installed ACE 3.21.4 canCarry, canInteractWith, addCanInteractWithCondition and canLoadItemIn source without modifying references. The ACE condition registration helper is an internal API and remains guarded for availability. Engine lockInventory is local, hence per-machine enforcement. No running Arma game process before build. Pending runtime: Zeus laptop pickup action, crate inventory/hotkey, Eden intel, ACE carry/drag/load, already-open crate at attachment, respawn/JIP, collision and successful hacking, plus an unmarked nearby control object. No Git metadata, commit, push or publishing.

Package validation: all twelve files checksum-verified in Fieldlink-0.1.0.94.zip.


## 0.1.0.95: Urgent rescue-beacon alarm (2026-12-07)

Replaced beacon/beacon_alert.wav with the user-supplied ES_Scifi, Alarm, Alarms 02 - Epidemic Sound.mp3 from Downloads. Kept the full approximately 7.54-second clip, converted to mono 44.1 kHz 16-bit PCM WAV and applied +12 dB gain. The original file remains unchanged. Existing sound classname, path, 1.3 playback gain, eligibility checks and beep-only behavior are unchanged. No popup or continuous looping added. Asset provenance: supplied by the user for this mod; no third-party license terms were independently verified.

Validation: WAV decode, duration/format and sample peak checks passed without clipped samples. Build and package results below. In-game alarm loudness and mix still need user review. No Git metadata, commit, push or publishing.

Final validation: HEMTT exited zero with nine PBOs and 170 SQFs; six existing advisory lints. All twelve archive files checksum-verified in Fieldlink-0.1.0.95.zip, and extracted PBO audio hash matches the replacement WAV.


## 0.1.0.96: Beacon alarm volume adjustment (2026-12-07)

User approved the replacement alarm and requested slightly more volume. Increased CfgSounds playback gain from 1.3 to 1.6, approximately +1.8 dB. Audio file, pitch, duration and triggering behavior unchanged. Source sample peak times new gain is 0.958 full scale, leaving headroom for the individual sound; final in-game mix remains a runtime check. No Git metadata, commit, push or publication.

Validation: HEMTT exited zero, nine PBOs and 170 SQFs, six existing advisories. Package-Build.ps1 checksum-verified all twelve files in Fieldlink-0.1.0.96.zip.


## 0.1.0.97: Communications tablet first round (2026-12-07)

Added tablet-owned login, cosmetic password animation, Home, Settings and BFT under addons/tablet. The inventory item opens with rebindable Ctrl+Shift+T. Uses approved 4K Fieldlink tablet art, six physical clickable function keys, map zoom keys and power/close. Item world model remains the existing generic radio placeholder. No CTAB code, textures or dependency imported; supplied Reference/CTAB studied read-only for BFT lists, markers and cursor readouts.

Profile save/load stores role, six app assignments and five map preferences locally. Copies are detached from live settings until Save. The server checks one Commander per side and real curator access for Zeus, including restored profiles. Invalid/disconnected/dead/changed-side sessions are released on requests. Other role changes remain unrestricted for this first round. Home exposes only implemented BFT and Settings apps.

BFT provides numbered equipped squad members/fireteam colors, equipped group positions/size icons, occupied same-side vehicle icons/callsigns, map pan/zoom/centre and satellite/topographic switching. Viewport survives app transitions and reopening. Lower-right player/cursor grids and ASL elevations plus horizontal distance/bearing are included. Shared markers support categories, labels, stationary/direction, formation size, author/time, revision-protected editing, deletion and a replaceable contact alert. Server validates source owner, carried tablet, alive/session/side, bounded marker input and author/Commander/Zeus mutation rights. Side-filtered snapshots serve JIP; no unrestricted global marker broadcast.

Scope boundaries: all roles currently have BFT/Settings. No specialist apps, messaging/cameras/UAV, network-key cross-side sharing, radio-network/jamming integration, configurable sync cadence or 6/8/10-digit grid selection. Native terrain grids used. Markers persist only for the mission. Respawn requires login again. CTAB full feature parity is not claimed. Rescue beacon remains user-accepted and unchanged.

Validation: production validators passed 58 SQF-VM cases for profile schema/copy isolation, role policy, marker catalog/ranges/types and heading normalization. HEMTT and package results below. Full UI and engine multiplayer behavior are untested: especially hardware hitboxes, map viewport/readouts, marker click/edit flows, Commander contention, side isolation and JIP. See ../Systems/Communications-Tablet.md for test instructions and reference provenance. No Git metadata; no commit, push, installed-mod replacement or publishing.

Final validation: HEMTT exited zero, compiled 185 SQFs and built ten PBOs with six pre-existing advisory lints and no new tablet warnings. Package-Build.ps1 verified all thirteen archive entries by SHA256 in Fieldlink-0.1.0.97.zip. No Arma runtime was launched.


## 0.1.0.98: Map-local marker setup (2026-12-07)

Changed tablet marker creation to the requested double-click workflow. The event captures both world position and screen click; a compact controls-group menu opens at that click and clamps inside the map at its edges. Type, label, heading and formation size remain editable. Place is the only creation submission, Cancel creates nothing, and moving the mouse while configuring cannot change the captured target. Existing-marker Edit uses the same popup anchored to that marker. Removed the toolbar Marker control and its obsolete action handler. Server validation and marker sharing are unchanged.

Read CTAB's supplied marker-menu location flow as reference only; no reference files changed or code imported. No new folders. User reports first tablet build is showing in game; this popup change needs runtime checks for double-clicks, edge placement, combo dropdowns, Place/Cancel and existing-marker editing. No Git metadata, commits, pushes, installed-mod replacement or publishing.

Validation: HEMTT exited zero, compiled 185 SQFs and built ten PBOs with six existing advisories. Menu clamp bounds checked at the centre and all four corners. Package-Build.ps1 checksum-verified all thirteen entries in Fieldlink-0.1.0.98.zip. Popup interaction still requires in-game confirmation.



## 0.1.0.99: Tablet app launcher and Center label (2026-12-07)

Replaced the Home screen's large text buttons with a four-column app launcher layout. Blue Force Tracker has an original radar glyph and Settings an original gear glyph, each on a rounded olive tile with a centered name underneath. A transparent click target spans each icon and label. Future apps can extend the grid; only implemented apps are shown. Existing role visibility, saved function-button assignments and navigation are unchanged. Corrected the BFT button spelling to CENTER. User confirmed build 98 marker setup works.

Ownership: UI layout/config and two PAA icons in existing addons/tablet folders; reproducible geometric icon generator in tools/Build-TabletIcons.py, temporary PNGs in work. No new folders or external artwork. No Git metadata, commit, push, installed-mod replacement or publishing. Initial build attempt was blocked by the running game; user closed it before this build.

Validation: original icon previews visually inspected, PAA conversion succeeded and layout uses square glyphs on the 4:3 tablet. In-game layout/font readability and icon/name clicks still need confirmation. Build/package result follows.

Final validation: HEMTT exited zero, compiled 185 SQFs and built ten PBOs with six pre-existing advisory lints. Package-Build.ps1 checksum-verified all thirteen archive files in Fieldlink-0.1.0.99.zip. No Arma runtime testing performed.



## 0.1.0.100: Saved tablet grid precision (2026-12-07)

Added the Settings grid dropdown for 6/8/10 digits (100/10/1 m), applied to player/cursor BFT grids and marker setup. Save/Load includes precision, with existing six-field saved profiles migrated to a six-digit default while preserving their other settings and role. User confirmed the icon-based Home screen looks good.

New tablet-owned grid/gridFormat functions read terrain grid configuration, including signed axes, offsets and numeric format bases. Numeric references are truncated to cell boundaries, padded per axis and wrapped every 100 km. Non-numeric/malformed configurations explicitly retain engine-native labels. No assumption of universal zero-origin grids, no alteration of printed terrain labels. Runtime mod-map compatibility remains to be tested.

Inspected installed Bohemia gridToPos source and Altis grid config read-only to verify origin conventions; CTAB's direct-world-coordinate formatter was not copied. New functions use existing tablet/functions ownership, no new folders. Shared BUILD is 100. No Git metadata, commit, push, installed-mod replacement or publishing.

Validation: 75 production SQF-VM cases passed, including profile migration/precision round trips and numeric grid fixtures for all precisions, boundaries, padding, shifted/reversed axes and wraparound. Build/package results below. Pending: Settings dropdown/save/load across missions, marker menu and BFT readouts, compare numeric labels against base and modded maps at several known grid lines; confirm native fallback if applicable.

Final validation: HEMTT exited zero, compiled 187 SQFs and built ten PBOs with six pre-existing advisories. Package-Build.ps1 verified all thirteen files in Fieldlink-0.1.0.100.zip by SHA256. No Arma runtime testing performed.


## 0.1.0.101: Local HTML tablet screens (2026-12-07)

Converted Login, Home, Settings, the BFT toolbar/readout, and the double-click marker popup to a self-contained local HTML/CSS/JavaScript document. Retained the approved 4K casing, physical function keys, native map navigation/view restoration, grid formatter, saved profile schema, and existing server authority. Rounded controls, vector app icons and short page transitions replace the native screen widgets. No external website, network assets, credentials, new runtime dependency or changes to radios/Signal Tool.

The tablet-owned web function uses a document-ready handshake and a fixed, whitelisted message protocol. Mission text is inserted as text, not markup; SQF-to-JS strings are encoded as numeric characters. Requests still use the existing server validation. Browser callbacks defer mutations until their JS dialog response completes; map readouts are capped at 10 Hz. Native map and HTML header/footer occupy separate rectangles to preserve map input. Popup placement remains at the captured double-click location and is clamped inside the map.

Removed obsolete native page controls, popup controls, two launcher PAA icons and their single-purpose generator after checking callers. The casing PAA remains. New files are in existing tablet/functions and tablet/ui folders; browser tests are in existing tools. Shared BUILD incremented once to 101. No Git metadata is present, so no branch/status diff, commit or push is available. No installed mod files changed or publishing performed.

Validation: 75 existing SQF-VM profile/role/marker/grid cases passed. New Chromium tests exercise page buttons, role selection, function assignments, precision, toggles, busy status, marker labels containing markup, toolbar/readout and hitboxes at two scales. Home, Settings, toolbar and marker screenshots visually inspected. The first build found that HEMTT 1.24 does not recognize the documented Arma 2.20 browser command. A single compileFinal adapter containing fixed source resolves parser compatibility; no user/page code is compiled. HEMTT still reports its unknown JSDialog event advisory. The installed Arma executable reports 2.22. Final build/package evidence follows.

Pending runtime: local document loading and JSDialog delivery in Arma; focus switching between HTML, native map and physical keys; dropdowns and popup placement at different UI scales; login and saved-profile loading; server rejection feedback; map view preservation; marker edits and sharing on dedicated/JIP sessions. Chromium and package checks do not prove those engine integrations.

Primary API provenance: https://community.bistudio.com/wiki/CT_WEBBROWSER and https://community.bistudio.com/wiki/ctrlWebBrowserAction. Local OpenDataAsURL/ExecJS bridge, no external URL permission. No CTAB code copied.

Final validation: HEMTT exited zero, compiled 188 SQFs and built ten PBOs. Six pre-existing advisories remain, plus the documented JSDialog event that this HEMTT version does not recognize (reported twice). PBO inspection confirms the new HTML and web function are included, and obsolete launcher PAAs are absent. Package-Build.ps1 SHA256-verified all thirteen files in Fieldlink-0.1.0.101.zip. No Arma runtime test or installed-mod replacement was performed.

## 0.1.0.102: Tablet browser startup and transparent screen (2026-12-07)

User reported a missing fieldlink_tablet_browser.colorBackground entry followed by a blank green screen. The latest client RPT confirms that config error and array-size warnings, but contains no SQF exception identifying the blank-menu cause. Added explicit transparent colorBackground to the browser class and removed opaque CSS backgrounds from full-page, BFT header and footer surfaces. The original casing artwork now supplies the screen background, avoiding a visibly inset green rectangle; marker popups and interactive controls retain their own readable fills.

Replaced standard window.confirm transport with the documented A3API.SendAlert native bridge. Added a PageLoaded handshake request, the documented safe point for ExecJS, alongside document startup. This addresses a suspected bridge/startup failure rather than claiming the RPT proved its cause. Existing whitelist, deferred mutations, server validation, map geometry and saved profiles are unchanged.

Validation: Chromium tests now mock the native A3API transport and verify transparent page background, startup, all existing interactions, marker text safety and scaled hitboxes. Tests passed. Primary API reference: https://community.bistudio.com/wiki/CT_WEBBROWSER. Pending in-game verification: no config popup, Login/Home render, buttons dispatch, original screen artwork shows through, BFT/popup focus and map navigation. No runtime acceptance claimed. User closed Arma for packaging. No Git metadata, commit, push or publishing.

Final validation: HEMTT exited zero, compiled 188 SQFs and built ten PBOs. Existing advisory lints remain; its older event registry also warns about the documented PageLoaded and JSDialog events. Package-Build.ps1 verified all thirteen archive files by SHA256 in Fieldlink-0.1.0.102.zip. No in-game test or installed-mod replacement performed.

## 0.1.0.103: Tablet native API lookup (2026-12-07)

User reports the tablet still blank after build 102. Latest RPT no longer reports the missing background setting and provides no startup SQF exception. Identified a JavaScript scope bug: the sender tested window.A3API, which is undefined when the host exposes A3API as a global lexical class. Changed the sender to test and call A3API directly with a safe typeof guard.

Reproduced the failed startup handshake using a global class A3API while asserting window.A3API is undefined. The previous implementation produced no startup message; the corrected implementation passes startup and the full Chromium interaction suite. This replaces the inaccurate window-property mock. Real Arma acceptance remains pending; the log alone does not prove the engine's injection shape.

Transparent backgrounds, native map and all previous behavior remain unchanged. Shared BUILD incremented once to 103. First build was blocked by an in-use build folder; requested that Arma and launcher be closed. No Git metadata, commit, push or publishing. Final package evidence follows when the lock clears.

Final validation: after the user closed Arma, HEMTT exited zero, compiled 188 SQFs and built ten PBOs. Existing advisories and older-parser browser-event warnings remain. Package-Build.ps1 verified all thirteen files by SHA256 in Fieldlink-0.1.0.103.zip. No in-game verification, installed-mod replacement, commit or push.

## 0.1.0.104: Arma browser host execution fix (2026-12-07)

Removed the tablet document Content-Security-Policy that prevented Arma ExecJS from delivering render state. The local page and native startup alert loaded previously, but the host response was blocked. No external resources were added; allowExternalURL remains disabled and mission text remains text-only.

Validation: controlled Arma 2.22 probes with the production document showed no ExecJS response with the policy and a successful response without it. A further in-engine probe rendered the Login page, confirmed visually and through the RPT. This probe used supplied login state at the main menu, not a normal mission or server login. Chromium interaction checks pass and now explicitly exercise host evaluation. Temporary game-root probe files were removed and the diagnostic game process closed. Normal mission startup, login, BFT and dedicated-server behavior still need confirmation. No commit, push, publication or installed-mod replacement.

Build verification: HEMTT completed 188 SQF files and ten PBOs. Existing advisory lints and the tool's unknown-browser-event warnings remain. Package-Build.ps1 checksum-verified all thirteen files in Fieldlink-0.1.0.104.zip.


## 0.1.0.105: Symmetrical tablet Settings icon (2026-12-07)

Replaced the uneven Settings outline with an eight-tooth rotationally symmetric gear and centered circular opening. Preserved the app tile, colors and behavior. Browser interaction and scaled-layout checks passed; inspected the rendered Home screen. In-game appearance remains for user confirmation. No Git metadata, commit, push or publishing.

Validation completed: HEMTT passed (188 SQF files, ten PBOs), retaining existing advisory/browser-event warnings. Package-Build.ps1 verified all thirteen files in Fieldlink-0.1.0.105.zip. No installed-mod replacement.


## 0.1.0.106: Tablet text messaging (2026-12-07)

Added Messages with a vector envelope icon, player/squad/side conversations, unread Home badge, 500-character composer and optional server-position grid attachment. Grid click opens BFT with a local position marker. Messages is assignable to the physical function buttons and saved with existing profiles. Existing profiles remain valid.

Ownership remains addons/tablet: new mail and mailValidate functions plus existing browser, response, server, profile and BFT draw interfaces. No new folder, external service, dependencies or CBA settings. Same-side online tablet recipients are server-resolved; UID/side mailboxes retain 100 messages and recent tokens suppress duplicate delivery. Three-second incremental polling returns at most ten new messages, with a directory only on the Messages page. One-second send cooldown. Existing HTML UI acceptance was confirmed by the user; new messaging is not yet runtime accepted.

Validation: browser navigation, draft/read/pending-send/attachment/safe-text/scaled-layout tests pass. SQF-VM passes 88 cases including message bounds/types and profile assignments. Reviewed actual Home/Messages renders. Pending: dedicated multiplayer recipient isolation, delivery with screen closed, reconnect history, group changes and native BFT attachment focus. No Git metadata, commit, push, publication or installed-mod replacement. See Communications-Tablet.md for history and offline-recipient limits.

Final packaging: HEMTT exited zero, compiled 190 SQFs and built ten PBOs. Existing advisory and older-browser-event registry warnings remain. Package-Build.ps1 checksum-verified all thirteen files in Fieldlink-0.1.0.106.zip. New messaging still awaits runtime multiplayer acceptance.


## 0.1.0.107: Tablet message feedback and automatic contact alerts (2026-12-07)

Added original local message chime (new incoming rows only, own/history duplicates excluded), bold sender labels, unread sender summaries and a blinking caret/focus ring for text fields. Corrected BFT footer sizing so distance/bearing fits below the two grid lines.

Replaced manual Contact action/type with local player Suppressed/Hit event reports. Server verifies caller/equipment/hostility, uses its reporter position, throttles updates and expires alerts after 60 seconds. Only same-side Battlefield Commander, Platoon Leader and Zeus snapshots receive contact coordinates. Normal marker permissions unchanged. Reports do not require tablet login. Hull-only vehicle impacts are outside this initial player-event path.

Implementation stays in addons/tablet; added incomingFire function and message.wav, with reproducible generator under tools. No new folders, dependencies or settings. Removed obsolete Contact UI, action route and manual catalog entry. Existing mission configurations need no class changes; restart the mission to load event handlers and sound config.

Validation: browser tests pass including explicit caret movement/blink, sender visibility and footer bounds at three viewport sizes. Production SQF-VM tests pass 88 cases, including rejection of retired contact type. Rendered Messages/footer inspected. Audio delivery, combat event behavior, respawn and dedicated role filtering still need runtime tests. See Communications-Tablet.md for source reference and limitations. No Git metadata, commit, push, publication or installed-mod replacement.

Packaging complete: HEMTT exited zero with 191 SQFs and ten PBOs, retaining existing advisory/browser-event warnings. Package-Build.ps1 checksum-verified thirteen files in Fieldlink-0.1.0.107.zip. PBO inspection confirmed message.wav and incomingFire are included. Runtime acceptance remains pending.


## 0.1.0.108: Squad Assignment first pass (2026-12-07)

Added freely selectable Squad Leader role between Platoon Leader and Infantry. Its Squad Assignment app follows the user's sketch: player list with current group first, fixed own Gold leader, two four-slot fireteams with top leader slots, add-member controls, Star of Life Medic and radio RTO toggles. Defaults Red/Blue, customizable White/Red/Green/Blue/Gold (engine Yellow). Squad-name field drives real group callsign/BFT labels. Radio details deferred.

UID-backed roster and colors save with tablet preferences; offline saved members retain slots. Apply validates on server, creates/reuses a managed group, moves selected living same-side players, names/selects leader, and dispatches local native color changes. Removed prior managed members are separated only if still in that group. Unrelated spawn-group members remain untouched. Duty metadata does not grant ACE medical traits or switch other players' tablet roles. Offline/dead members are skipped and not automatically assigned later. Max 12 slots per team bounds payloads. No new folders/dependencies.

Validation: Chromium suite passes drag/click assignment, colors/duties, save/apply payload, fixed leader, directory ordering/draft preservation and Fn access. SQF-VM passes 100 production-validator/profile cases. Squad render reviewed. Engine multiplayer group transfer, leadership locality, ACE colors, reconnect/respawn and simultaneous leaders remain pending runtime checks. Source remains without Git metadata; no commit, push, publication or installed-mod replacement. See Communications-Tablet.md for exact lifecycle/limits.

Packaging complete: HEMTT exited zero, compiled 194 SQFs and built ten PBOs, retaining existing advisory/browser-event warnings. Package-Build.ps1 verified all thirteen files in Fieldlink-0.1.0.108.zip. Runtime squad grouping/color tests remain pending.


## 0.1.0.109: Clear or remove squad slots (2026-12-07)

Single-clicking X clears the player and Medic/RTO flags, preserving the slot. Double-click removes the entire member slot. The first Fireteam Leader slot remains fixed but clearable, preserving the agreed leader-first layout. Roster validation now accepts one to twelve slots per fireteam so reduced layouts save/reload. Actual group removal still occurs on Apply Squad.

The first click updates the existing DOM instead of rebuilding the row, allowing Chromium to deliver the double-click to the same X. Browser checks cover single clear, double removal, protected leader and saving a reduced team. Production SQF tests pass 101 cases including leader-only roster validation. In-game double-click feel remains pending. No Git metadata, commit/push or installed-mod replacement.

Packaging verified: HEMTT exited zero (194 SQFs, ten PBOs); existing advisory/browser-event warnings remain. All thirteen archive files checksum-verified in Fieldlink-0.1.0.109.zip.


## 0.1.0.110: Exclusive squad duties and duty colors (2026-12-07)

Medic and RTO toggles are now mutually exclusive; leaving both off is allowed. Apply Squad assigns Medics Green and RTOs White regardless of their fireteam color; ordinary members use the selected fireteam color. Squad Leader remains Gold. Removing a duty restores the team's color on the next apply. Older dual-duty profiles normalize to Medic only on validation/load. No medical traits or equipment are granted.

Validation: browser tests pass both direction switches and clearing duties. SQF-VM passes 117 cases including old-save normalization and color overrides across every supported base color. In-game color display still requires confirmation. No Git metadata, commit/push or installed-mod replacement.

Packaging verified: HEMTT completed and built ten PBOs; existing advisory/browser-event warnings remain. All thirteen archive files checksum-verified in Fieldlink-0.1.0.110.zip.



## 0.1.0.111: My Squad (2026-12-07)

Added a read-only My Squad app for all tablet roles, including Infantry, with saved function-key assignment. It shows the current engine group name/leader, applied Fieldlink fireteams, team leaders and Medic/RTO duties. Highlights the viewer and uses native team colors. Groups without applied Fieldlink assignments still show their actual leader and members. Unsaved leader drafts and offline saved slots are not exposed as current members. No Reports app added.

Message shortcuts select the squadmate's private conversation, and Find on BFT centers the existing map on their current position. Message requires an available player carrying a tablet. Shortcuts recheck current membership and availability; message delivery retains existing server validation. The app cannot edit assignments, colors or roles. AI can appear in the roster but do not have player shortcuts.

The authenticated server endpoint resolves only the requesting player's current group, with no client-supplied target group. Responses are capped at 128 members and requested every two seconds only while My Squad is open, with a server throttle. No member positions are included in the roster response. Metadata must match the group's assignment owner. Implementation stays in addons/tablet, adding mySquad and extending the existing browser/profile/server interfaces. No new folders, dependencies, external services or copied reference code.

Validation: Chromium checks pass read-only rendering, safe labels, own-team summary, live member removal, disabled messaging, shortcut payloads, deferred recipient selection and saved Fn assignment. SQF-VM passes 118 validation cases. Render reviewed. Pending in-game/dedicated checks: two-player assignment updates, changing groups, reconnect/respawn, private message targeting, BFT centering and Fn save/load. No Git metadata, commit, push or installed-mod replacement.

Packaging verified: HEMTT exited zero, compiled 196 SQFs and built ten PBOs, with existing advisory/browser-event warnings. All thirteen archive files checksum-verified in Fieldlink-0.1.0.111.zip.



## 0.1.0.112: Intel Library (2026-12-07)

Added Intel Library for every tablet role, with a book icon and saved physical function-button assignment. Uses existing Communication Intel records and their unlocked-side list. Open/Refresh fetches titles and audio availability, paged at fifty entries. Selecting an entry retrieves its text; reopening or Refresh picks up newly unlocked records. No new unlock rules, authoring tools or Reports app.

Play recording and Stop reuse the existing jamming intel audio interface for private mission-file or Zeus-recording playback. Finder autoplay and the existing diary remain unchanged. Tablet list/read requests require an equipped authenticated player; the server derives their side and rejects inaccessible IDs. Existing audio requests independently recheck unlocked-side access. The tablet never sends recording chunks or complete text libraries through the HTML bridge. This does not change the existing diary synchronization traffic.

Intel text is rendered safely as plain text with diary line breaks preserved; embedded diary commands, images and rich formatting are not executed or displayed. The reader remains open when audio starts; leaving the app does not stop playback, and Stop audio is available without selecting an entry.

Implementation stays in addons/tablet, with intel/intelData functions and existing UI/profile/dispatcher interfaces. Declared the actual fieldlink_jamming dependency for intel ownership/playback; dependency chain checked for cycles. No new folders or external assets. No reference code copied.

Validation: 125 SQF-VM cases pass, including other-side list/direct-ID exclusion, text/audio metadata, paging bounds and saved function assignments. Chromium checks pass all-role access, empty library, safe text, line breaks, stale selection responses, paging, Play/Stop payloads and Refresh. Render reviewed. Pending runtime: mission-file and Zeus-recording playback through the tablet, collecting/refreshing intel, dedicated-side isolation, late join/reconnect and saved Fn keys. My Squad multiplayer acceptance also remains pending. No Git metadata, commit, push, publication or installed-mod replacement.

Packaging verified: HEMTT exited zero, compiled 198 SQFs and built ten PBOs, retaining existing advisory/browser-event warnings. Package-Build.ps1 checksum-verified all thirteen files in Fieldlink-0.1.0.112.zip.



## 0.1.0.113: Squad helmet cameras (2026-12-07)

Added the Fieldlink Helmet Camera inventory/Arsenal item (fieldlink_helmetCamera, mass 2). Carrying it exposes the carrier as a camera source to their actual squad, without a specific helmet or tablet required on the source. This first item uses the existing vanilla radio world model and GPS inventory artwork as placeholders, with its own classname/name. No visible helmet attachment, item auto-supply, recording, zoom, thermal or night-vision mode added.

Helmet Cameras is available to every tablet role and can be saved to physical function buttons. The list shows available equipped squad members, their applied fireteam and a self label. AI and self-view are included for solo testing. Select a name to view, Stop viewing to release the feed. Sources are live same-group/same-side units with the item. The authenticated server resolves source objects and validates each selection; client checks continue while watching. No enemy or out-of-group directory is sent.

One local 512-pixel render target/camera is created only while watching. The camera follows the source eye direction with a small side/front offset; vehicle interiors and mod helmets need visual checking. No video frames are transmitted by Fieldlink. Directory traffic refreshes every two seconds only while the app is open. PiP must be enabled in the viewer's video settings; the mod does not change that setting. Feed teardown terminates only Fieldlink's render target, destroys the camera and removes its frame handler on stop, app change, tablet close, death, item removal or membership loss. A missing source shows Feed unavailable.

Implementation remains in addons/tablet: cameraAllowed, cameraServer, camera plus the existing HTML/native UI, config, profile and authenticated dispatcher. No new folder, dependency or CBA settings. CTAB create/deleteHelmetCam files were inspected read-only as behavior references; no code or assets copied. Uses documented cameraEffect render targets and setPiPEffect: https://community.bistudio.com/wiki/cameraEffect and https://community.bistudio.com/wiki/setPiPEffect.

Validation: Chromium checks all-role app access, saved Fn assignment, safe camera names, list/selection persistence, stop dispatch, unavailable state and scaled preview/control layout. SQF-VM passes 126 profile/validation cases; these do not simulate live camera rendering or engine membership checks. Runtime pending: actual feed orientation and clipping standing/crouched/prone/in vehicles, PiP disabled behavior, self/AI/player feeds, multiple viewers, switching cameras, inventory removal, group/side changes, death/disconnect, reopening, JIP and cleanup without disturbing other camera mods. No Git metadata, commit, push, publication or installed-mod replacement.

Solo check: give yourself a tablet and the camera item in Arsenal, open Helmet Cameras and select yourself. For a separate source, give an AI in your group the camera item in Eden, or use `this addItem "fieldlink_helmetCamera";` in that unit's init. Enable Picture-in-Picture in video settings. A remote human source still needs later multiplayer validation.

Packaging verified: HEMTT exited zero, compiled 201 SQFs and built ten PBOs, retaining existing advisory/browser-event warnings. All thirteen archive files checksum-verified in Fieldlink-0.1.0.113.zip.



## 0.1.0.114: Helmet camera browser overlap fix (2026-12-07)

User's self-camera selection was accepted but the opaque HTML preview remained visible. Replaced the overlapping full-screen browser/native picture layout with separate header and left camera-list browsers and a dedicated native preview region on the right. Native name/fireteam and availability labels accompany the picture. Self-view remains supported. No camera eligibility or item changes.

Validation: 126 SQF validation cases pass. Browser tests cover the narrower camera menu and stop controls. The previous runtime log had no matching camera/SQF error. This corrects the overlapping control geometry; actual image visibility, PiP behavior and camera angle remain for in-game confirmation. No Git metadata, commit/push, publishing or installed-mod replacement.

Build/package verification: HEMTT exited zero (201 SQFs, ten PBOs), with existing advisory/browser-event warnings. Browser suite passed. All thirteen archive files checksum-verified in Fieldlink-0.1.0.114.zip.



## 0.1.0.115: Stable tablet settings and compact Home (2026-12-07)

Selecting the already-open page now returns before destroying controls, including Home and physical Fn buttons. Settings toggles update their existing DOM nodes, and function-key assignments update native button actions/tooltips in place. Grid precision already updates without a rebuild. Role changes still navigate Home; changing the BFT map type still recreates its native map as required. Home tiles are roughly half their previous width/height with less padding, preserving readable glyphs and labels in six columns.

Validation: Chromium suite passes, including preservation of the Settings main element, toggle and pending role selection across preference updates. 126 SQF validation cases pass. Home preview inspected. In-game flicker, changed Fn actions, compact tiles and necessary BFT redraw remain for runtime confirmation. No Git metadata, commit/push or installed-mod replacement.

Phone HTML feasibility reviewed: Snake state/rules remain in step/action; current screen/list/cell rendering and menu selection would be replaced while retaining physical buttons and CBA controls. Phone conversion, imported audio, selectable tones, five volume levels/Vibrate, timed caller sequence, world-audible ringing/AI reaction and missed-call callback remain planned, not implemented in this tablet-only update. User confirmed full ringtone/vibration loops with pauses, one-shot alerts, full dial clip plus three ringback plays, immediate early cancellation and unreachable ending. Phone text messaging is deferred.

Packaging verified: HEMTT exited zero (201 SQFs, ten PBOs), retaining existing advisory/browser-event warnings. All thirteen archive files checksum-verified in Fieldlink-0.1.0.115.zip.



## 0.1.0.116: HTML phone and personal notification sounds (2026-12-07)

Implemented the local HTML phone screen while retaining handset artwork, physical controls, directory, server voice connection and SQF Snake rules. Added saved ringtone/vibration preferences, preview/stop, five volume levels plus Vibrate, and missed-call callback history. Caller timing plays the full dialing clip, three additional ringbacks and unreachable, with server-owned answer cutoff and cancellation. Ringing uses local attached emitters for nearby listeners, private vibration and a modest hostile-AI hearing response on the AI owner. Server state is checked every 0.2 seconds, sent on changes and a one-second heartbeat; audio samples remain installed assets, not network payloads.

Tablet Settings adds four text tones and five general-alert tones, previews and profile migration. The message event uses the selected one-shot tone. General alert delivery has an interface for future events; command/artillery orders and phone texting remain deferred. Preserves build115's in-place preferences and compact Home tiles.

Imported 17 converted mono OGG copies from the user's sibling Media directory. Originals/reference folders untouched. New folder: addons/tablet/sounds owns tablet notifications. Removed obsolete native phone list/cell rendering, old phone ring, old tablet message sound and its dedicated generator. No mission classname migration required. Details and runtime checklist: docs/Systems/Phone-Audio.md.

Validation: HEMTT compiled 210 SQFs and ten PBOs; 30 phone and 129 tablet SQF-VM checks passed. Both Chromium suites passed, covering bridge startup, preferences, safe labels, Snake updates/rebound controls, and tablet layout. Phone previews inspected. In-game phone HTML/controls, sound levels and all dedicated/AI/late-join behavior remain unverified. No Git metadata, commit/push, publication or installed-mod replacement.

Package verification: HEMTT exited zero with existing advisory lints and browser-event metadata warnings. All 13 files checksum-verified in `.hemttout/Fieldlink-0.1.0.116.zip`. Packed contents include phone.html and all 17 converted sounds; retired ring.wav and message.wav are absent. No installed mod replacement.


## 0.1.0.117: On-screen phone volume and tablet alert volumes (2026-12-07)

Moved phone minus/volume/plus controls into the HTML display, above Open/Back on every page. Removed the outboard native controls and obsolete control ID. Existing levels 1-5 and Vibrate, saved phone preferences and server ringtone behavior are retained.

Tablet Settings now has independent Text volume and Alert volume controls: Mute or 20/40/60/80/100 percent, without vibration. Previews and delivered notifications use the matching category's volume. Changing volume stops an active preview. Save/load includes both levels; existing profiles migrate to 100 percent, preserving their prior loudness. Future command/artillery alert categories remain deferred until their events exist.

Validation: HEMTT exited zero, compiling 210 SQFs and ten PBOs, with existing advisory/browser-event warnings. 132 tablet SQF validation cases and both browser suites passed, including profile migration, independent volume choices and phone control bounds. Both Settings previews inspected. Runtime handset placement, perceived audio volume/mute and cross-mission save/load remain for in-game confirmation. No new folders, Git metadata, commit, push, publication or installed-mod replacement.

Package verification: all 13 archive files checksum-verified in `.hemttout/Fieldlink-0.1.0.117.zip`. Previous packages preserved.

## 0.1.0.121: Preserve speaker shape across distance LODs (2026-12-08)

User screenshot showed nearby purple/red speakers becoming angular. The exporter was decimating the entire mesh down to 595 triangles, including the cylindrical grille and end surrounds. Replaced that with connected-component protection: the same 5,422 grille/end-bumper/radiator faces remain in every visual LOD, while smaller fittings simplify. Four visual levels now contain 13,998 / 10,566 / 7,990 / 6,257 triangles, ordered 1/2/3/4. These are conservative LODs; higher far-instance cost is the explicit tradeoff. No claim that resolution names define switch distances. No Painter project or authoring mesh edits.

Validation: exact protected face signatures match in all lower meshes; ten LODs pass exporter validation and MLOD readback retains both finish selections and texture paths. Highest-level end coverage still passes 15,552 rays. Forced-LOD previews and HEMTT packaging checked; actual engine selection/zoom behavior and multiple-instance performance need user runtime review. No new folders, installed-mod replacement, commit/push or publication. Existing checkout has no Git metadata.

## 0.1.0.120: Speaker finishes, enlarged scale and Painter 2024 (2026-12-08)

User reported near-black game shading and undersized appearance; requested six additional finishes and Painter 2024 editing for stickers. Measured source width was the intended real 228.8 mm, not an export shrink. User selected 1.5x scale; all game mesh/collision/shadow/contact/memory LODs now match 343.2 mm width. Existing mounting offsets may need adjustment.

Found grille PNG bytes were only 2-6 sRGB due to linear values being written as color bytes. Body normals were outward and outward shadow rays were clear. Replaced the tiled UV/material pipeline with unique Body and Details texture sets, correctly encoded color maps, data normals and Super materials. Black grille is now 50-79 sRGB bytes. Added gray/pink/blue/purple/red/orange classes with body/details hidden selections; original black class retained. Removed obsolete grille_co/nohq/smdi PAA maps and grille/matte RVMATs from the active addon after replacement.

New sibling art folder `Models/JBL Charge 6/Painter` owns native .spp, FBX, enlarged Blender/GLB, maps, UV layouts and guide. Created in installed Painter 2024/10.1.2 with API 0.3.3. Seven finish layers and a sticker layer per texture set. User's Red Flannel layer and other live painting were preserved; do not regenerate/close the user's .spp. Final refresh kept custom layers. Original real-size geometry master remains source input; current game exporter consumes the enlarged Painter blend.

Validation: zero sampled UV overlap pixels at 1024 and no zero-area UV triangles for both sets; FBX reimport width matches source/P3D at 343.2 mm. All ten P3D LODs accepted, 15,552 near-end rays pass, material paths and hidden selections present across visual LODs. Painter mesh reload succeeded and native viewport was inspected. HEMTT passed eleven PBOs / 210 SQFs with existing advisory/browser-event warnings; speaker PBO checksum matched. In-game colors, scale, placement and dedicated/JIP attachment remain pending. No installed-mod replacement, commit/push, publication or ZIP. Details: [Portable-Speaker.md](../Systems/Portable-Speaker.md).

## 0.1.0.119: Round speaker ends and continuous radiator surround (2026-12-08)

User screenshot identified visible gaps around the end radiators and a triangular-looking body outline. Removed the three-lobe radial modulation and replaced separate bumper/suspension meshes with a continuous circular annulus on each side. Recessed disks overlap their seats. Regenerated editable master, GLB, game import scene, P3D and distance LODs; addon/class, attachment origin and gameplay scope remain unchanged. No new folders or dependencies.

Validation: all ten export LODs pass; 15,552 sampled near-end rays hit the near face rather than passing through a gap. Close LOD is 13,998 triangles. Blender front/end previews and HEMTT packaging checked for this revision; runtime sun/shade and placement/attachment acceptance remain pending. Build incremented once to 119. No Git metadata, commit/push, installation or publishing.

## 0.1.0.118: Black Charge 6 speaker prop (2026-12-08)

Added `addons/speaker`, owning the original black JBL Charge 6 model, PAA maps, materials and `fieldlink_speaker_charge6` Eden/Zeus class. User explicitly requested Fieldlink integration, placeability and vehicle attachment. Uses existing Fieldlink shared macros/category and House simulation, with native scripted attachTo setup documented in [Portable-Speaker.md](../Systems/Portable-Speaker.md). No music, pairing, inventory or player mounting menu is implemented. No existing systems removed.

Editable art/export scenes, generator, GLB, reference-only images and previews live in `E:/Arma/Ironburrow Mods/Models/JBL Charge 6`. Authored geometry and procedural woven maps from official JBL visual/specification references, with no imported manufacturer mesh or photographic game textures. Existing beacon export scripts inspected read-only. Nominal width 228.8 mm; modeled detail bounds approximately 228.8 x 99.0 x 95.8 mm. No fitted carrying strap. Four visual LODs, closed shadow, convex collision/view/fire LODs, four ground contacts and three memory points. Highest LOD has 14,000 triangles; Geometry mass is 0.96 kg.

Validation: all ten LODs accepted by Arma3ObjectBuilder; independent MLOD readback checks LOD count, memory name and virtual texture/material paths. Front/rear art and reduced game-mesh Blender previews inspected. HEMTT 0.1.0.118 builds eleven PBOs and compiles the existing 210 SQFs; existing advisory/browser-event warnings remain. Speaker PBO contains the binarized model, both materials and three PAA maps. Runtime scale, sun/shade materials, shadow, collision, LOD transitions and vehicle attachment including dedicated/JIP/locality transfer remain untested. No Git metadata, commit/push, installed-mod replacement, release or publication. No new ZIP created; build output is `.hemttout/build`.


## 0.1.0.122: Regular intel in the library and acquisition notifications (2026-12-08)

User confirmed dedicated-server voice and the configurable notification work function correctly; the reported voice failure was an active jammer. Regular collected intel was missing from the library because it queried only Fieldlink's server records.

Added a client-local adapter for the vanilla BIS_fnc_initIntelObject diary subject. The library merges that player's delivered regular intel with side-authorized communications intel, keeping 50-entry pagination and separate IDs even for matching titles. Reading regular intel stays local, without uploading content or broadening recipients. An Open original diary button retains access to native pictures and marker links that the text-only HTML reader does not render. Generic briefing subjects and arbitrary third-party intel systems are not imported.

Communications intel now sends Arma's standard intelAdded notification to players on the newly unlocked side. Notification is triggered at the server award transition, after its duplicate-side guard, rather than on diary snapshots. Repeated sync, JIP and respawn history delivery do not replay acquisition alerts. Existing finder-only audio autoplay and private replay are retained. Regular intel keeps its native notification.

Inspected the installed Arma 3 functions_f_curator.pbo Objects/fn_initIntelObject.sqf read-only for the diary subject and notification call. No game/reference source copied into the addon. New functions belong to addons/tablet/functions; no new folders. Existing speaker work through build121 preserved.

Validation: HEMTT exited zero (213 SQFs, eleven PBOs), retaining existing advisory/browser-event warnings. 138 SQF validation cases and Chromium suite passed, including mixed-page boundaries, duplicate titles/ID isolation, empty lists and regular-intel read/diary controls. Actual vanilla diary acquisition, configured recipients, dedicated notification delivery, late join and native diary opening need runtime confirmation. No installed-mod replacement, commit/push or publication; repository still has no Git metadata.

Package evidence: all 14 files checksum-verified in `.hemttout/Fieldlink-0.1.0.122.zip`, including the existing speaker addon. Previous packages retained.


## 0.1.0.123: Infantry tablet branches, leadership and BFT (2026-12-08)

Added Infantry/Armor/Air branch selection ahead of the existing Login screen. Infantry now offers Battlefield Commander, Platoon Leader, Squad Leader and Infantryman; Armor/Air retain Crewman/Pilot as first-pass logins. Removed active Zeus login/authority paths. Old saved roles migrate without granting legacy access.

Added Command Team and Platoon Headquarters roster editing by reusing tablet-owned squad assignment. Applied server rosters supply inherited HQ BFT and Medic/RTO/fireteam capabilities; only logged-in leaders can edit their own team. Other active leaders cannot be reassigned as members. Transferred members are removed from former server rosters. HQ view inheritance does not grant commander marker editing. Existing general apps remain all-role; specialist apps and higher-level platoon/squad linking are deferred. No new folders or reference imports.

BFT now sends server-filtered personnel tracks: own squad only for Infantryman; own individuals plus side-wide squad/HQ symbols for Squad Leader; own headquarters plus squad/commander symbols for Platoon Leader; group symbols for Commander. Symbols follow tablet-role leaders. Vehicle tracks are limited to authorized individuals. Same-side shared markers and existing map controls remain. Permission updates clear stale track catalogues.

CBA Configure Addons > Fieldlink > Tablet has typed per-side role limits and separate Unlimited choices. Default Commander limit is one; other leadership roles default Unlimited. Zero/invalid numeric input disables new claims. Lower limits do not evict existing sessions. Optional unassigned expanded BFT defaults off and grants visibility only. CBA registration is preInit with a declared settings dependency; documentation inspected from CBA's official API, no source copied.

Profile v2 saves branch, role preference, existing settings and expected capabilities. Missing permissions show a confirmation before restoring preferences; restricted shortcuts stay assigned but locked. Full/disabled saved leadership slots offer Infantryman fallback. Login rechecks server capacity. Leader roster templates save separately per role and require Apply for current mission assignments. Offline/dead saved players require reapplication when available. Current general apps stay usable; no fake Medic/RTO tools are introduced.

Validation: 188 SQF validation cases and Chromium checks pass, including current/legacy profiles, role/branch mismatch, typed limits, HQ/solo authority boundaries, BFT policy, restore warning, locked keys and headquarters layouts. Settled branch/HQ/warning previews inspected. HEMTT compiled 219 SQFs and eleven PBOs with existing advisory/browser-event warnings. Dedicated assignment/locality, concurrent login, reconnect/respawn, side isolation, role-specific map appearance and live permission transitions still require in-game testing. Existing phone/radio/notification and speaker work preserved. No Git metadata, installed-mod replacement, commit/push or publication.

Package verification: all 14 files checksum-verified in `.hemttout/Fieldlink-0.1.0.123.zip`. Previous packages retained. Final HEMTT build exited zero. No installed-mod replacement.


## 0.1.0.124: Resolve the player's actual Intel diary section (2026-12-08)

User reports ordinary collected intel appears in the map's Intel section but not the tablet, and has deferred multiplayer acceptance of build123 until other players are available. The prior adapter queried one hard-coded subject name. Replaced that lookup with local allDiarySubjects discovery: match the vanilla internal name case-insensitively, the Intel internal name, or the localized/displayed Intel label, then query using the exact returned subject name. Briefing and Fieldlink communications diary categories are excluded from this import. Only records already delivered to this player are read.

Native entry IDs now include their source subject to avoid collisions between multiple Intel sections, and accept numeric or string record identifiers. Open original diary uses that entry's actual source subject. Added a metadata-only diagnostic when the discovered subject list or imported record count changes; it does not log intel titles/bodies. No ACE dependency or copied game/reference source. Existing communications unlock/notification and tablet leadership behavior are unchanged. Implementation remains in addons/tablet; no new folder.

Validation: HEMTT exited zero, compiled 220 SQFs and built eleven PBOs with existing advisory/browser-event warnings. 193 SQF validation cases pass, including alternate/localized subjects, briefing exclusion, distinct IDs and retained diary target. Browser regression passed on retry after an existing asynchronous input-test timing failure. The user's exact runtime subject/record shape was not captured; actual acquisition/list/read/open-diary behavior still needs in-game confirmation. A future failure can be diagnosed from the bounded diary-scan log. No Git metadata, installed-mod replacement, commit/push or publication.

Package verification: all 14 files checksum-verified in `.hemttout/Fieldlink-0.1.0.124.zip`; prior archives preserved.


## 0.1.0.125: Squad Medical and MASCAL alerts (2026-12-08)

Added Squad Medical, available only through the existing server-validated Medic assignment. Other roles retain the new Alerts inbox but cannot request patient readings or send MASCAL. Saved profiles/function buttons do not grant permission. Medical membership follows the assigned engine squad, including self and AI, with a 32-patient bound (the assignment UI supports at most 25 people). Server EntityKilled records retain squad casualties while their bodies exist; a living replacement with the same UID excludes the previous casualty. Body cleanup removes the record. No persistent casualty archive is claimed.

Vanilla shows conscious/incapacitated/dead and damaged hit points; unsupported BP/HR/BR/blood/bleeding readings are N/A. Standard ACE shows systolic/diastolic pressure (reversed from the ACE getter return order), heart rate, five descriptive blood-loss states and active bleeding. BR is N/A because this adapter has no genuine breathing-rate measurement. The read-only detail panel uses an original body diagram with per-part open, bandaged and stitched wounds, fractures and tourniquets. It never opens ACE's treatment menu or invokes treatment. Wound descriptions are resolved through ACE's wound class catalogue/localization. KAT, ACM and PIR-specific physiology remains unsupported and unvalidated.

Display severity is a Fieldlink game policy, not an automatic ACE triage assignment: black only for dead; red for unconscious/incapacitated, cardiac arrest, hemorrhage class 3/4, HR below 40/above 180 or systolic BP below 80; yellow for recorded injuries/pain, bleeding or any lesser hemorrhage; green otherwise. Vanilla uses incapacitation for red and damage/injury for yellow. This is a first-pass game policy requiring runtime tuning, not medical advice. Future medical adapters must supply their own supported readings/criteria.

Patient polling occurs every two seconds only with the medical page open. Server chooses patients and issues short-lived tickets to their owning machines, grouped by owner. Owners return bounded data only to the server. Reply relay rechecks ticket, sender ownership, squad membership, session, equipment and current Medic capability. Only the selected patient's injury details are requested. Old, duplicate, wrong-owner and out-of-scope replies are rejected. Readings become visibly stale after six seconds; revoked assignments clear cached readings. There is no health-state mutation or global broadcast. Real multiplayer locality, packet volume and ownership migration still require testing.

MASCAL button computes the sender, squad, living unconscious/incapacitated count, separate dead count and position on the server. It delivers to equipped same-side assigned medics and stores a read copy for the sender. Thirty-second per-sender cooldown prevents repeated button spam. Alerts are mission-local, per-side/UID, bounded to 100 entries; client polls at three-second intervals in batches of at most ten. The inbox defaults to newest first with optional priority-then-newest sorting, critical priority badge, detail expansion, explicit Mark as read and Locate on BFT. Read state is retained server-side during the mission. The coordinate uses the existing grid converter with ten-digit precision independent of the user's BFT setting; unusual nonnumeric terrain grids retain the honest native-grid fallback. Alert coordinates/counts are snapshots at send time, not live tracks.

MASCAL has an independent selectable tone and Mute/20-100 percent volume in Settings, saved at preference index 9. Old profiles gain defaults. Alerts sound once for newly received unread entries; replaying history from before client startup is silent. Recipient assignment is checked at send time; offline players are not added retroactively. No command-order generation or other specialist alerts are introduced.

Implementation remains entirely in addons/tablet, with version metadata in addons/main. No new folder, runtime dependency, reference import or CBA setting. Installed ACE 3.21.4.117 PBO source was inspected read-only (medical_status getBloodPressure, medical_gui updateInjuryList, medical_vitals updateState) for interoperability; original Fieldlink functions and SVG/HTML were authored. Existing radios, phone, BFT permissions and pending native Intel fix retained.

Validation: 212 SQF-VM cases cover severity, bounded medical payloads, profile migration, sound limits and access boundaries. Dedicated browser checks cover role visibility, card updates without replacing controls, stale/removal states, body selection, readonly interaction, safe text, alert sorting/read actions, sound settings and small/large layouts. Existing tablet browser regression also run. Build/package results recorded below. In-game validation pending: vanilla and standard ACE readings/injuries, dedicated server with two squads/medics, enemy isolation, assignment removal/transfer, owner migration, death/respawn/body cleanup, JIP/reconnect/read-state, MASCAL count/grid/sound/cooldown and packet load. Test with a fresh mission and the same build on server and clients. No Git metadata, installed-mod replacement, commit/push or publication.

Final validation for 0.1.0.125: all 212 SQF cases, the existing tablet browser suite and the new medical browser suite pass. HEMTT exited 0, compiled 228 SQF files and built eleven PBOs. Medical/alert source and compiled functions were confirmed in the tablet PBO. Package `.hemttout/Fieldlink-0.1.0.125.zip` contains 14 checksum-verified files. Existing packages retained. Browser screenshots reviewed for card grid, body detail and alert list. No Arma runtime or dedicated-server acceptance is claimed.


## 0.1.0.126: Expanded tablet access for unassigned players (2026-12-08)

User chose the server option for unassigned players, not automatic human-count detection. Broadened the existing fieldlink_tablet_unassignedBft option and renamed its visible label to Expanded tablet access for unassigned players (Configure Addons > Fieldlink > Tablet). Default remains off; existing server configuration for that same option is retained. Enabled unassigned players gain current general apps, Squad Medical/MASCAL, squad setup and specialist Medic/RTO/fireteam capabilities, across Infantry, Armor and Air. Their BFT remains Squad Leader-level unless an explicit leadership role already gives a different view. Assignment permissions replace expanded specialist access. No automatic Battlefield Commander login, slot claim, Commander marker-management permission or future Commander-tool permission is granted; future apps must enforce their own explicit capability boundary.

Players using expanded squad setup see the squad layout rather than the Command Team layout. Server authorization now uses the capability already checked by the dispatcher. Applied rosters retain both effective management role and actual login role. When an expanded user forms a populated team, they retain management of that team while the option remains enabled, but lose the unassigned specialist grant. Team members receive only their assigned duties. Switching off the option removes expanded management and dependent non-leader roster authority. Native leadership-role management remains unchanged. A stored roster must still match the current group, side and leader session. Saved preferences never establish permission.

Validation: 221 SQF policy/profile cases pass, including all branches, expanded medical access, no automatic Commander view and assignment overriding expanded grants. Existing tablet browser tests and medical browser tests pass; added expanded Home, Squad Assignment layout and Settings status assertions. Live Configure Addons toggles, roster creation/assignment/revocation, saved settings and dedicated-server access transitions still require runtime confirmation. No Git metadata, installed-mod replacement, commit/push or publication.

Packaging validation for 0.1.0.126: HEMTT exited zero, compiled 228 SQF files and built eleven PBOs. All 14 files checksum-verified in `.hemttout/Fieldlink-0.1.0.126.zip`; prior packages retained. No installed-mod replacement.


## 0.1.0.127: Orders, command alerts and active-order BFT panel (2026-12-08)

Orders is available to all tablet roles and physical function-button assignments. Actual Infantry Squad Leaders can issue Move, Hold, Defend, Attack, Regroup and Withdraw to equipped living squadmates individually, or to Fireteam 1/2 from their applied roster. Fireteam delivery goes to every eligible member, with individual response states. Infantry Platoon Leaders target actual logged-in Squad Leaders across their side and may add up to 500 characters of written instructions. Headquarters visibility alone does not grant order authority. Expanded unassigned/squad-manager access supports ordinary squad orders, not platoon-wide or BFC commands. Future BFC order tools remain out of scope.

Choose on BFT retains the local draft and enters a dedicated double-click location-picking mode. A double-click returns to Orders with the selected position; it does not create a shared map marker. Cancel/leaving the map exits picking mode. Outside this mode, the original double-click marker editor remains. Map coordinates and command recipients are revalidated on send. A recipient disappearing from the directory does not silently retarget the draft to someone else.

Alerts contains a short ORDER overview, sender, target/type, location and View details link. Full instructions and Acknowledge/Unable/Complete are only in Orders. Sender sees individual response statuses and may cancel their own order. Completion is terminal; an Unable recipient may later acknowledge/complete if circumstances change. Cancelled orders reject responses. Orders and statuses survive reconnect for the same UID/side for this mission, but are not profile-persisted. Historical delivery stays bound to the original recipient UIDs; joining a fireteam later does not inherit old orders. Switching sides prevents reading the previous side's orders.

Relevant active order locations appear on BFT for the sender and recipients. Completed recipients no longer see that active target; sender sees it until all recipients complete or the sender cancels. Bottom-center BFT panel shows the recipient's active order type, sender and View details button. Multiple active orders can be cycled. The right grid/elevation/distance readout remains alongside it. This panel links directly to the selected order. Map icons stop drawing after eight seconds without an order sync; the inbox/panel retains last-known history.

Command orders have their own selectable one-shot tone and Mute/20-100 percent volume, saved at preference index 10. Existing profiles gain Tone 2/full-volume defaults. Alerts polling batches coalesce newly arriving notifications; MASCAL has sound priority if both types arrive in the same batch. Previously received history does not replay a notification on reconnect. No radio/phone or medical-state changes.

Server authority validates player ownership, current session, equipment, side, issuing role/capability and live recipients. Recipients can change only their own response, authors only cancel their own orders. Text reaches the browser through the existing code-point encoding and is rendered as text. Send tokens suppress retries while the order remains stored. New orders have a two-second sender cooldown. Mission storage is bounded to 512 orders globally; only cancelled/fully completed records may be evicted to make room. If all records are active, further sends are rejected. Three-second incremental synchronization delivers at most ten revised records per batch, ordered by revision; there are no whole-map broadcasts. Recipient directories are requested only with Orders open. Alert inbox limits remain unchanged.

Implementation stays in addons/tablet with metadata in addons/main. Added order validation, scope/mode, transition, target resolution, server and local workflow functions. No new folder, dependency, external assets or CBA settings. The prior unassigned-access option and native Intel-library runtime checks remain pending as before.

Validation: 259 SQF-VM cases pass, including all order types, malformed/location rejection, same-side nonparticipant and cross-side exclusion, response transitions, HQ authority boundaries and profile/audio migration. Existing tablet/medical browser suites plus the new Orders suite pass. Browser checks cover drafts, sender/recipient controls, safe text, Alerts links, command settings, picking prompt and active-order footer/cycling at three scales; screenshots reviewed. Live dedicated-server tests remain: SL individual/fireteam and PL orders; target/role/group/side changes before send; cross-side isolation; reconnect/JIP; simultaneous responses and duplicate sends; cancel/completion; map-picking return; notification preferences and packet load. No Git metadata, commit/push, installed-mod replacement or publication.

Final package evidence: HEMTT 0.1.0.127 built 11 PBOs and compiled 235 SQF files after the final server ownership guard. Package-Build.ps1 exited 0 and verified all 14 archive entries against source SHA-256 hashes. Test archive: .hemttout/Fieldlink-0.1.0.127.zip. Existing lint suggestions remain; no Arma runtime validation was performed.



## 0.1.0.128: BFT drawings, squad order sharing and debrief (2026-12-08)

BFT Draw opens Pan, Freehand, Straight, drawing visibility, Undo stroke and Done drawing controls. Draw by left-dragging on the native map, use Pan/right-drag for navigation, and return to the normal toolbar when finished. Ordinary drawings are mission-local server records, scoped to the Arma group at creation. Current members of that group can see squad drawings; leaving the group removes access. Platoon Leaders may select Squad only or Entire side. Actual Battlefield Commander drawings are always forced to the whole same side. Enemy clients never receive these drawings. Only the author can undo their own latest visible stroke. Deleted/disbanded groups do not transfer drawings into unrelated replacement groups.

Orders now has Draw route. This opens BFT in a separate draft drawing mode with freehand/straight strokes and undo, then Back to order preserves the draft. Choose on BFT still selects the order position separately. Sending snapshots the route into the original order; route strokes do not become ordinary squad drawings. The original same-side Squad Leader recipient of a PL order may use Share Squad Order. This adds current human squad members to that same order, including members who equip a tablet later, sends new recipient alerts, and gives each recipient an independent response. Repeating share does not reset responses or duplicate alerts for existing recipients; repeat sharing can add newly joined members. Forwarded recipients cannot reshare, and cancelled orders cannot be shared. Server rechecks actual role, side and original recipient membership.

Complete hides that order's target and route for that recipient only. Other recipients remain active until their own completion or sender cancellation. Ordinary squad drawings remain. Replay Order centers BFT on the selected historical order and shows its target, order number and route without changing any completion status. Debrief displays all orders the current user is authorized to receive or authored, including completed/cancelled history. Exit replay/Exit debrief returns to the live view. These are local viewing modes, not shared state changes. A completed order may be replayed repeatedly. History is for the current mission, not across mission restarts; reconnect retrieves the same UID/side history. Group changes do not revoke previously delivered order history, while ordinary drawing membership follows the current group.

Geometry is validated as finite in-terrain 2D points. Each stroke is limited to 64 points; long freehand strokes are sampled down locally, with coordinates rounded to 0.1 meters. Each order allows 16 strokes. Mission limits are 1024 ordinary drawing records and 512 orders; completed order eviction was removed so debrief history is not silently lost. At capacity, new writes are rejected explicitly. Undo records count toward the drawing bound. Drawing synchronization starts when BFT is open, with at most eight missing strokes per response; an in-progress initial catch-up may finish after closing the map. Orders sync at most one changed record per response. Initial/backlog catch-up runs in 0.3-second batches, otherwise existing three-second polling remains. No per-frame geometry broadcasts. Browser updates receive route counts, not the geometry, and unchanged order HTML state is suppressed. Native map rendering rejects offscreen strokes and hides overlays after eight seconds without fresh authorized synchronization.

Implementation stays in addons/tablet, plus shared BUILD metadata. Added drawing validation/visibility/server/client and order sharing/map-visibility policy functions. No new folder, dependency, external assets, CBA setting, keyboard shortcut or reference import. Native map commands checked against Bohemia documentation: https://community.bohemia.net/wiki/drawLine and https://community.bistudio.com/wiki/Arma_3:_User_Interface_Event_Handlers . Existing markers, BFT tracking, medical apps, phone and radio flows are retained.

Validation: 289 SQF-VM cases pass, adding geometry bounds, group/side exclusion, original-recipient sharing authority, cancellation, individual completion and read-only replay. Existing tablet, medical and orders browser suites passed, plus new drawing/replay suite at three toolbar scales. Screenshots reviewed for the drawing toolbar and order details. Build/package evidence follows below. Runtime tests remain: actual freehand/straight mouse input and right-pan; PL to SL delivery then Share Squad Order to two members; completing on only one tablet; repeat share/new member; author undo; squad transfer and enemy separation; Commander side-wide drawings; replay/debrief exit; dedicated/JIP/reconnect and larger drawing/history packet and frame-rate measurements. Use a fresh mission with the same package on server and clients. No runtime acceptance, installed-mod replacement, commit/push or publication claimed. Workspace still has no Git metadata.

Final package validation for 0.1.0.128: HEMTT exited 0, compiled 241 SQF files and built eleven PBOs. Package-Build.ps1 exited 0 and checksum-verified all 14 files in .hemttout/Fieldlink-0.1.0.128.zip. Earlier archives retained. No installed-mod replacement or publication.



## 0.1.0.130: Long freehand strokes (2026-12-08)

Fixed the 64-point simplification branch using an explicit indexed loop in drawingAppend. The previous select predicate incorrectly used _forEachIndex outside a forEach loop. Long strokes now retain their start and latest endpoint through repeated reductions, staying within 64 transmitted points. Width, color, sharing and replay are unchanged. Leaving the map control still cancels an unfinished stroke. No new folder or dependency.

Validation: 303 existing checks plus four invariants for each of 2000 sequential samples passed (8303 assertions). HEMTT exited 0, compiled 242 SQF files and built eleven PBOs. All 14 archive files verified in .hemttout/Fieldlink-0.1.0.130.zip after the user closed Arma. Actual mouse drawing still needs runtime confirmation. No commit, push or publication.

## 0.1.0.129: Drawing width and colors (2026-12-08)

Native BFT drawing lines now explicitly request width 5 instead of leaving drawLine's width unspecified. This applies to ordinary drawings, order routes, draft previews and replay/debrief. The Draw toolbar has a labeled color dropdown: Gold, Red, Blue, Green, White, Orange, Purple and Black. The selected color is captured at stroke start, so later picker changes affect new strokes only. The selection is retained across tablet openings in the current client UI session. No new saved-profile setting was introduced.

Stroke records carry an optional bounded palette index. Server validation rejects nonnumeric, fractional and out-of-range values. Shared drawings and order routes retain that index through delivery, replay and debrief; labels still distinguish historical order mode. Records without an index retain their contextual color. Existing sharing boundaries, geometry limits and permission checks are unchanged. Implementation stays in addons/tablet with shared BUILD 129; no new folders, dependencies or keybinds.

Validation: 303 SQF-VM checks pass, including all palette values and invalid color payloads. Drawing browser suite passes at three toolbar scales, including color selection for ordinary drawings and order routes. Screenshot reviewed. Packaging initially blocked because Arma is using .hemttout/build; user asked to close Arma and launcher. Native perceived thickness, recipient colors and replay colors still require in-game validation. No commit/push or publication.

Final validation: after Arma closed, HEMTT build exited 0, compiled 241 SQF files and built eleven PBOs. Package-Build.ps1 checksum-verified all 14 entries in .hemttout/Fieldlink-0.1.0.129.zip. No runtime appearance or multiplayer acceptance is claimed.



## 0.1.0.131: Tablet support requests (2026-12-09)

Implemented a shared Support inbox and request composer in addons/tablet. Combined RTO mode offers CAS, Medevac, Transport, Air Resupply, Ground Resupply, Adjust Fire and Fire for Effect. Server-controlled Configure Addons > Fieldlink > Tablet Support options select combined/split RTO, simple/detailed CAS and Medevac forms, and medic Medevac permission. Defaults: combined, simple, medic Medevac enabled. Assigned split-mode RTOs choose JTAC or Forward Observer; choice is stored by side/UID for the mission and survives reconnect. Specialty change requests go to the current roster leader through Alerts and require approval. Expanded unassigned access grants both. Saved app shortcuts do not establish permission. Existing Medic and RTO assignments remain exclusive; new Logistics and Artillery crew duties are selected in the same roster, saved with it and reflected in My Squad. No new login role or full Armor command hierarchy was introduced.

Requester/provider identity and side are resolved on the server. Logged-in Pilots appear on foot as well as in aircraft. Logistics/Artillery providers require their assigned duty (or expanded unassigned access). Directories show current vehicle and Available/Busy; busy providers still accept queued requests. Ground and Air Resupply are hidden separately when no eligible provider exists. Vehicle names are informational: weapons, ammunition, cargo capacity and inventory are not automatically validated. Providers can mark unsuitable requests Unable. The system dispatches player tasks, not AI strikes, supplies, aiming or firing.

Mission requests have an idempotent submission token, one active task per provider, explicit acceptance, cancellation by author, Unable with optional reason, reassignment preserving form/history and provider-local optional 3D markers. Queues list received order and do not automatically activate the next request. Pilot-seat entry changes Accepted to En route; within 2 km of the CAS target or transport pickup/delivery point changes to On station. Non-artillery completion is manual by provider. Offline/dead/ineligible providers trigger an alert; requester can cancel or reassign. Prior providers retain request history but cannot operate reassigned requests or show their 3D markers. Updates create Support alerts using existing command-tone preferences and a View support details link. Old alerts do not replay sound after reconnect.

Simple CAS supports double-click target submission. Detailed CAS uses labeled IP/BP, Target and Egress points, click-dot-then-click relocation and Confirm Locations. Auto buttons populate heading, target elevation in meters ASL and requester-to-target bearing; IP distance is nautical miles and BP meters. Laser bearing assumes requester is designator. Callsigns and ten-digit grids are filled from map confirmation; friendly location is a snapshot. Target and friendly smoke colors are independent text fields. Laser code, Other details, optional remarks and descriptive timing are included. Timing does not schedule actions. Native map gestures and actual 3D rendering require runtime testing.

Detailed Medevac provides pickup selection/current-position snapshot, contact fields, five manual precedence counters, equipment checkboxes with exclusive None, matching litter/ambulatory totals, single-choice security and Smoke Signal/None/Other pickup marking. Smoke requires a typed color. Line eight is omitted; optional Nuclear/Biological/Chemical checks are initially empty. No automated ACE precedence mapping. Transport selects pickup/drop-off; resupply selects delivery/current position. Both remain simple regardless of detailed-form setting.

Artillery shares one form for Adjust Fire and Fire for Effect. Engagement/control options and Message to Observer are optional. At My Command waits for the author's Send Fire Command. After acceptance, adjustments/effect/repeat and crew replies append to the same request history. The observer alone gets End Mission; the artillery crew has Unable and Firing finished/Report splash updates, never Complete. Crew handles aiming/firing manually. No separate marking mission: marking remains a field of the artillery request. Separate tablet jamming behavior is deliberately not added; support uses existing tablet transport.

Bounds: 256 requests retained per mission, 64 ordinary updates per request (closure still allowed), 4000 aggregate form characters, 500 per field, 1000 per update. Synchronization sends one changed record per response, normal three-second polling and 0.3-second backlog catch-up. No per-frame network broadcast. Browser receives detailed fields/history only for the selected request. Directory refresh is requested while Support/JTAC/FO is open. Dedicated-server packet sizes/frame time remain unmeasured.

Validation: 8308 existing/extended SQF assertions and 49 support policy checks pass. Support browser tests cover empty initial synchronization, CAS controls, independent smoke fields, Medevac totals, exclusive equipment, provider hiding, no replacement of unchanged typing fields, artillery ownership controls, same-request updates, safe text and three screen sizes. Existing tablet, medical, Orders and Drawings browser suites pass. HEMTT exited 0, compiled 250 SQFs and built eleven PBOs. Final archive contains 14 checksum-verified files. These are source/browser/package checks, not Arma or dedicated-server acceptance.

Pending runtime and earlier multiplayer backlog: [Tablet Support QA](../Technical/Tablet-Support-QA.md). Includes role/specialty transfer, simultaneous requests, reconnect/JIP, native map placement, 3D markers, actual alerts and server load. First pass uses existing roster leaders to assign ground duties; broader Armor/Air command features remain future work. References (Abyssal Tools reviewed at eca6f114f7469ae2316d37396c6c4bd8b2647471 and the local nine-liner form addon) were design references only, kept read-only with no source/art imported. No new folder, external service, dependency or keybind. Workspace has no Git metadata. No commit, push, installed-mod replacement or publication.


## 0.1.0.132: Shared Battlefield Commander and branch logins (2026-12-09)

Armor login now lists Battlefield Commander, Platoon Leader, Vehicle Commander and Crewman. Air lists Battlefield Commander, Squadron Commander, Flight Commander and Pilot. Infantry role order is unchanged. Profiles accept the new branch-role combinations. This change establishes login identities, not the yet-to-be-designed Armor/Air crew command workflows. New non-BFC roles retain general apps and existing expanded-unassigned policy until those workflows are defined.

Battlefield Commander capability and Command Team ownership no longer require Infantry. All three branches use the same commander access, headquarters inheritance, marker-management rights and same-side BFT group view. The existing server login counter already counts role/side regardless of branch, so BFC remains one shared configurable pool, not three separate quotas. BFC BFT includes actual Vehicle/Flight/Squadron Commander markers; Infantry viewers can see a BFC regardless of that commander's chosen branch. Infantry visibility otherwise remains unchanged. New leadership identities cannot be dragged into another leader's roster. Existing Platoon Leader limits still apply by role across the side; no new vehicle/air slot-limit settings were introduced.

Infantry Squad Assignment and Platoon Headquarters no longer show Logistics/Artillery support-duty selectors. The server strips those duties on apply and ignores old stored support duties from Infantry leaders, preventing saved rosters from retaining hidden grants. Medic/RTO controls stay. BFC Command Teams are intentionally exempt so their controls and permissions remain identical in all branches. Expanded unassigned support access retains its existing explicit server-option behavior.

Loading a saved occupied leadership slot now offers that branch's entry role (Infantryman, Crewman or Pilot) instead of failing outside Infantry. The availability warning uses branch-neutral text. Login still rechecks the shared limits. Expanded management fallback handles non-Infantry leaders as a squad manager without pretending their future native command workflow exists.

Validation: 8343 tablet SQF assertions, 49 support policy checks, existing tablet browser regression and new branch browser checks pass. New coverage includes exact role ordering, saved profiles, equal BFC policy across branches, occupied-role rejection, all-branch leader tracking, Infantry Medic/RTO-only UI and identical BFC Command Team controls. HEMTT exited 0, compiled 250 SQFs and built eleven PBOs; all 14 archive files verified in .hemttout/Fieldlink-0.1.0.132.zip. Shared-slot contention, BFC team inheritance, branch switching and stale-duty revocation still require dedicated-server testing. Added to Tablet-Support-QA.md. No Git metadata, commit/push, installed-mod replacement or publication. No new folder or dependency.


## Future-feature note (2026-12-09)

Added EMPs to [Future features](../Future-Features.md) at user request. Deferred idea only; no implementation, scheduling or behavior decided. Documentation-only, no build/version change.


## 0.1.0.133: Armor crews and platoons (2026-12-09)

Implemented in addons/tablet. Armor Vehicle Commanders get Manage Crew, with a crew name, Tank/Artillery/Mechanized type and same-side logged-in Crewman directory. Click or drag members into the roster, then Apply. Commander identity is fixed. Crewmen get read-only My Crew with crew type, commander, members and linked platoon. Crew assignment creates/manages the individual crew's Arma group; only previously managed removed members are detached. Transfers clear prior Armor membership and stale Infantry roster duties. Infantry roster transfers also revoke prior Armor membership.

Armor Platoon Leaders get Manage Platoon. Choose a name/type and link matching applied crew records. This operation never joins players, changes engine group leaders or renames crew groups. A crew belongs to one platoon; a type change removes incompatible links. Server validation enforces role, side, supported type, distinct identities and bounds (24 crewmen, 32 linked crews). Absent previously assigned members can be retained; new assignments require logged-in Crewmen. Applying a saved template revalidates current eligibility. Save/Load Template is explicit and saves identities without granting permissions. New pages can be assigned to tablet function buttons. Battlefield Commander access stays branch-independent.

Armor BFT resolves assigned platoon vehicles on the server and deduplicates by vehicle object, including multiple occupied land vehicles if a crew splits. No individual crew dots are transmitted for this view. When fully dismounted, the last observed crew vehicle remains until destroyed/captured/replaced. The existing YOU position arrow remains. Same-side Infantry squad leaders and other Armor platoon leaders appear as group markers. Unlinked crews see their own vehicles plus those group-level contacts. Platoon links persist in mission server memory across reconnects; saved client templates never restore authority automatically. JIP/respawn locality still needs runtime testing. Armor HQ members explicitly assigned through a BFC retain existing HQ access until assigned to an Armor crew.

Artillery crews gain the artillery duty. The Vehicle Commander is the support-request contact, preventing duplicate provider entries for every crewman. Existing queued support handling is unchanged. Separate Air command workflows remain deferred. No new folder, dependency, keybind, external service or imported reference code.

Validation: 18 new SQF-VM template checks, 8343 existing tablet assertions and 49 support checks passed. New Armor browser tests cover assignment payloads, type filtering, read-only UI, saved-template controls, safe text and draft preservation during polling. Tablet, branch, Support, Medical, Orders and Drawings browser suites passed. Manage Crew and My Crew screenshots inspected. HEMTT exited 0, compiled 255 SQF files and built eleven PBOs. This does not establish native UI, group locality, dedicated-server or JIP acceptance. Runtime checklist is in Tablet-Support-QA.md. Workspace has no Git metadata; no commit, push, installed-mod replacement or publication.

Package verification: tools/Package-Build.ps1 exited 0 and checksum-verified all 14 archive entries in .hemttout/Fieldlink-0.1.0.133.zip. No installed mod was replaced.


## 0.1.0.134: Optional All Units BFT view (2026-12-10)

Added Configure Addons > Fieldlink > Tablet > Allow All Units BFT view, a server-enforced checkbox disabled by default. When enabled, every logged-in tablet role gets an All Units toggle in the BFT header. Toggle on replaces normal role-based tracks with same-side logged-in leadership markers (BFC, Platoon/Squad/Vehicle/Squadron/Flight Commander). Each marker follows that leader. Armor crew names/types provide Tank, Artillery or Mechanized icons; Armor platoon names are retained. No individual crew/squad member tracks or enemy tracks are added. Existing user map markers and the YOU arrow remain. All Units leadership tracks display even if the normal Groups layer is off; returning to normal respects saved layer preferences.

The server validates the setting on every snapshot and toggle request. Disabling it removes the button and returns clients to normal on their next synchronization (normally two seconds while the tablet is open). Login resets the toggle off; it is not saved in the profile. It grants no new app, assignment, command, marker-edit or drawing-sharing permissions. No AI-only engine groups or unregistered leaders are inferred. Selection works during map drawing/order/support picking because the button is separate from the tool row. Implementation stays in addons/tablet, with one new registered track-building helper, no new dependency, folder or keybind.

Validation: new All Units browser checks pass for default-hidden behavior, all branches, active state, map-picking coexistence and three sizes. Existing tablet and drawing browser tests plus 8343 SQF assertions passed. HEMTT exited 0, compiled 256 SQFs and built eleven PBOs. Native Arma rendering, dedicated side isolation, live setting changes and reconnect behavior remain pending. No Git metadata exists in this checkout; no commit, push, installed-mod replacement or publication.

Package verification: all 14 files checksum-verified in .hemttout/Fieldlink-0.1.0.134.zip. Existing archives preserved.


## 0.1.0.135: Air organization, mechanized links and engineers (2026-12-10)

Implemented in addons/tablet. Flight Commanders get Manage Flight, Squadron Commanders get Manage Squadron, and Air personnel get My Flight. Pilots select Fixed Wing or Rotary themselves, allowing mixed flights. Commanders who also fly can select their own type and receive support requests. Each pilot links to one flight and each flight to one squadron, without joins, group renames or engine-leader changes. Templates have names, up to 32 identity-based links and explicit Save/Load/Apply. Applying checks same-side logged-in Pilot or applied-flight eligibility, retains previously assigned offline identities and deduplicates repeated submissions. Profiles validate the new app shortcuts. Aircraft type is mission-scoped, not a weapon/capacity guarantee.

Limited Air BFT shows the viewer's flight, or all linked flights for the Squadron Commander. Mounted pilots sharing an aircraft produce one aircraft track; on-foot personnel retain group markers. Current branch/role/side and live tablet eligibility are checked. Saved templates do not grant authority. Existing BFC access remains unchanged. Roster records survive reconnect within the mission; new-mission assignment is explicit.

Accepted CAS, Medevac, Transport and Air Resupply requests add the current provider to the requester's BFT, regardless of normal hierarchy. The marker follows the aircraft when mounted, otherwise the provider. Pending, Unable, Completed and Cancelled requests do not grant this track. Reassignment switches the provider; disappearance, death, side change or lost eligibility removes it. A track may remain if normal hierarchy independently authorizes it. Existing request statuses, queue and completion controls remain. Ground and artillery requests are not included in this temporary air-provider visibility rule.

Squad/Headquarters management and Manage Crew now link to Attachments & Engineers. Infantry Squad Leaders can attach up to eight same-side Mechanized crews. Each crew links to one infantry squad. Squad members see the attached crew vehicle; the attached crew sees the squad-leader marker. Either leader can detach. Tank/Artillery crews are excluded; changing away from Mechanized clears the link. No groups are merged and existing Armor platoon membership remains. BFT attachment visibility is checked against current side, type and applied squad membership.

Roster leaders assign Engineer / Recovery duty to applied personnel, including themselves. A Vehicle Commander can designate their applied crew as an Engineer / Recovery crew, separately from Tank/Artillery/Mechanized type. Current roster membership determines eligibility; transfers/removals revoke obsolete individual grants. The Engineer app lets each eligible player advertise any combination of Repair, Rearm, Recovery and Refuel. No selections means Engineer. Services are self-declared labels, not inventory validation or additional repair powers. Duties and service choices are mission-scoped and survive reconnect by identity.

Every living same-side engineer is added to every BFT view, including limited and All Units views. The marker follows their vehicle or their on-foot position. Engineers in one vehicle share one marker with combined labels; unconscious/incapacitated engineers are labeled DOWN, dead/disconnected engineers disappear. Extra tracks replace duplicate normal object/member tracks. These service and attachment markers are not hidden by the ordinary Groups/Vehicles layer switches. No new login role, addon option, folder, dependency or keybind was added. Battlefield Commander tools remain the next separate design/implementation scope.

CAS picker clarification: Detailed support forms under Configure Addons > Fieldlink > Tablet Support determines whether CAS offers IP/BP, Target and Egress; simple mode offers only Target. Solo status does not select the picker mode. Native map selection remains a runtime test.

Validation: 138 new SQF-VM checks cover Air roster bounds/copies and active support-track state/side/recipient scope. Existing 8343 tablet assertions, 49 support checks and 18 Armor checks pass. New browser tests cover mixed flights, squadrons, personal type selection, engineer duty/services, mechanized attach/detach, safe labels, draft polling and layouts. Existing Tablet, Branch, Armor, Support, Medical, Orders, Drawings and All Units browser suites pass. Flight and Engineer screenshots reviewed. HEMTT exited 0, compiled 263 SQFs and built eleven PBOs. Actual Arma locality, native map rendering, dedicated side isolation, reconnect/JIP and traffic remain unverified. See Tablet-Support-QA.md. Workspace has no Git metadata; no commit, push, installed-mod replacement or publication.

Package verification: all 14 entries checksum-verified in .hemttout/Fieldlink-0.1.0.135.zip. Packed tablet HTML was extracted and byte-compared with the tested source. No installed mod was replaced.


## 0.1.0.136: Commander operations and announcements (2026-12-10)

Implemented in addons/tablet. Op Board is available to every logged-in role. Battlefield Commanders in any branch build one mission-scoped plan per commander/side using private map strokes and ordinary marker types. The private planner never submits its content to the shared marker/drawing stores. Draw the whole plan first, then drag rectangular phase areas, name/describe them, reorder or remove them and review clipped phase geometry on the native map. Phase previews are live native-map views rather than stored image captures. Markers are included by anchor position; crossing strokes are clipped at the rectangle boundary. Add All Phases displays the complete source plan.

Save Private Draft uploads bounded chunks to the server; Publish explicitly copies that saved draft into an immutable published revision. Further edits stay private until republished. All same-side users can browse published phase descriptions. Another BFC cannot read a private draft, but can set Current Phase on a published same-side operation. Data persists only within the mission, including reconnect; client profiles do not grant publishing authority. Limits: 64 strokes of up to 64 simplified points, 96 markers, 24 phases, 2,000 characters per phase description, and 180,000 serialized characters per plan. Transfer uses at most thirty 6,000-character chunks. Repeated catalog/audience/history sections are omitted when unchanged. Published clipping is cached locally instead of recalculated every frame.

Players choose one phase, all phases, Follow Commander, or Auto from a selected phase. Auto requires entering then leaving that phase alive; death/respawn resets crossing state and does not advance. It changes only that player's overlay, not the commander's Current Phase. A player can hide overlays at any time. Ordinary shared drawings/markers and order replay remain independent. One operation overlay selection is active per player at a time. New publication resets the command Current Phase to the first phase and refreshes selected content.

Command Overview is restricted to actual logged-in BFCs, not expanded solo access or inherited headquarters view. It lists same-side logged-in leaders, locations, active order summaries and outstanding support involving those leaders. It links to BFT and Orders. BFCs can send orders to same-side Infantry/Armor/Air leaders and inspect side orders; response controls remain recipient-owned. Overview is not a new sensor feed or an inferred readiness report.

Announcements target the side, branch, named formation or individual player, including pilots and armor crew. Server resolves the recipient set from current same-side tablet sessions and applied rosters. The recipient set is frozen when sent, so later reassignment does not alter acknowledgment history. Alerts shows the sender and message, plays the recipient's existing Command alert tone/volume, and exposes Acknowledge separately from Mark as read. Command Overview shows acknowledgment names/counts. History is capped at 100 announcements; messages at 2,000 characters. Requests have server authority, side/role checks and duplicate-token protection.

Infantry PL rosters previously represented headquarters only. Command Overview now provides explicit squad links for a platoon announcement audience. Each squad links to one Infantry platoon; this does not merge groups, change BFT rights or grant other capabilities. Armor platoons and Air flights/squadrons use their existing applied links. New assignments require current same-side leaders. No new folder, external dependency or keybind. No third-party source was copied. UAV, KAT Medical, ACM and additional sounds remain future work; PIR stays deferred.

Validation so far: 46 SQF-VM checks cover plan validation, geometry clipping, life-safe progression and side/private-draft access. Existing 8343 tablet assertions, 49 support checks, 18 Armor checks and 138 organization checks passed. New Commander browser suite and all existing Tablet, Branch, Armor, Organization, Support, Medical, Orders, Drawings and All Units browser suites passed. Reviewed Op Board and Command Overview screenshots. Actual native map input, dedicated replication, JIP, sender/recipient ownership and packet/frame performance remain unverified. Pending checks are in Tablet-Support-QA.md. Workspace has no Git metadata; no commit, push, installed-mod replacement or publication.


Final package verification: HEMTT built 11 PBOs and compiled 271 SQF files for 0.1.0.136. All 14 archive entries in .hemttout/Fieldlink-0.1.0.136.zip were independently SHA-256 compared with the build files. Packed tablet HTML was extracted and byte-compared with the tested source. Existing lint warnings remain; this is packaging evidence, not in-game validation. No installed mod was replaced.


## 0.1.0.137: Branch-filtered UAV app (2026-12-10)

Added the UAV app to every tablet login role and to saved function-button choices. Default Infantry drones inherit UAV_01_base_F (Arma Darter-style quadcopters); Armor lists unmanned LandVehicle vehicles; Air lists unmanned Air vehicles except those quadcopters. BFCs follow their selected branch for this list, as requested for this app. Only living same-side drones are returned. Spawn drones with their AI crews so the engine can resolve side and operate them. Empty drones with no resolved friendly side are excluded.

Configure Addons > Fieldlink > Tablet UAV provides three server-enforced EDITBOX settings: Additional Infantry drone classes, Additional Armor drone classes, Additional Air drone classes. Accept comma, semicolon, whitespace or newline-separated CfgVehicles classnames/base classes. Inheritance is supported, invalid classes are ignored, defaults remain, and shared additional classes may intentionally appear in multiple branches. Settings apply during the mission, do not persist as client tablet permissions, and cannot admit enemy or non-drone vehicles. This is an additive compatibility list, not an exclusive category reassignment or a restriction on the separate vanilla UAV terminal.

Drone cards show name/group, fuel, overall damage-derived condition, distance, active engine-reported operators and local terminal connection status. Locate on BFT centers a labeled position snapshot, not a new permanent live BFT permission. Connect, Open terminal and Disconnect use the engine connection API. Open terminal closes the tablet and opens Arma's native UAV interface for its cameras, waypoints, driving/piloting and turret controls. This first version does not embed a separate live UAV feed inside the tablet. A compatible UAV terminal must be equipped in the GPS slot; no item is spawned/swapped, mission connectability is not overridden, and the app does not forcibly take a control seat. Native terminal access outside Fieldlink remains governed by Arma and the mission.

Implementation stays in addons/tablet. Server authenticates existing tablet session, side and branch for both directory and action requests. Client verifies response identity, current page, side, branch and one-use request token before connecting or locating. Closed-page/stale replies are discarded. Requests time out visibly. Lists refresh only with the app open, at two-second intervals, capped at the nearest 64 eligible drones and reporting the total. Text fields are bounded and rendered as text, not markup. Connections are ordinary engine terminal connections and remain after the tablet closes; Disconnect explicitly releases them. No new keybind, folder or dependency. Existing CBA Settings dependency is reused.

Validation: 65 SQF-VM cases passed for the branch matrix, additional matches, all login roles, saved UAV function-button profiles and classname delimiters. New UAV browser checks passed for branch empty states, locate/connect/terminal/disconnect actions, disabled connections, safe mission labels and three viewport sizes. Existing 8343 tablet assertions and Tablet, Branches and Commander browser suites passed. UAV screen visually reviewed. HEMTT/package evidence is recorded below when complete. Native engine connection behavior, busy-seat arbitration, dedicated/JIP, actual config inheritance and server-setting replication still require Arma tests in Tablet-Support-QA.md.

API references studied, no third-party code copied: https://community.bistudio.com/wiki/connectTerminalToUAV , https://community.bistudio.com/wiki/UAVControl , https://community.bistudio.com/wiki/Arma_3:_Actions . No Git metadata in this checkout; no commit, push, installed-mod replacement or publication.


Final validation for 0.1.0.137: HEMTT exited 0, compiled 276 SQF files and built 11 PBOs. Package-Build.ps1 verified all 14 archive entries against the build files in .hemttout/Fieldlink-0.1.0.137.zip. Extracted tablet HTML matches the tested source byte-for-byte. Existing lint warnings remain. No installed mod was changed; Arma runtime and multiplayer verification remain pending.


## 0.1.0.138: Configure Addons categories (2026-12-10)

Reorganized all 53 CBA setting registration call sites under five top-level categories:

- Fieldlink Client and Server: Client, Server and Unconsciousness.
- Fieldlink Tablet: Roles and BFT, Support and UAV.
- Fieldlink Radios: Propagation, Tower Relaying, Audio and Rescue Beacons.
- Fieldlink Hacking: Puzzles.
- Fieldlink Debug: Voice and Radio Towers diagnostics.

Only category presentation changes. Setting identifiers, values/defaults, callback code, client/server enforcement and restart requirements are unchanged, so existing settings exports and profiles use the same keys. Keybinding categories and assigned controls are unchanged. Top-level setting labels live in the shared main script_macros.hpp; three settings-only obsolete category macros were removed after checking callers. The in-app UAV hint now points to Configure Addons > Fieldlink Tablet > UAV. No new settings, folder or dependency.

Validation: reversible category substitutions were compared with the original five preInit files, proving all other registration arguments unchanged. Every CBA settings registration was checked for the new categories. Runtime check pending: open Configure Addons, confirm all five categories and sections, then verify existing client/server saved overrides remain applied. No Git metadata exists in this checkout; no commit, push, installed-mod replacement or publication.


Package validation: HEMTT exited 0 for 0.1.0.138, compiled 276 SQF files and built 11 PBOs. All 14 entries checksum-verified in .hemttout/Fieldlink-0.1.0.138.zip. Existing lint warnings remain. In-game menu and saved-override validation remains pending. No installed mod was changed.


## 0.1.0.139: Optional KAT and ACM medical adapters (2026-12-10)

Added read-only medical adapters in addons/tablet. Patient-owner sampling selects Vanilla without ACE's blood-pressure API, otherwise ACM when ACM_core is loaded, KAT when kat_main is loaded, or standard ACE. Each optional component also checks its CfgPatches entry before reading its fields. KAT breathing and airway additionally require their enabled settings. No KAT/ACM requiredAddons entries, imports, new folders or new settings were added. Putting files in Reference alone does not activate anything. If both overhauls are loaded, ACM readings take precedence; this does not make the overhauls mutually compatible.

KAT reads actual breathing rate and, for the supplied 3.2 advanced vitals, oxygen saturation from kat_circulation_bloodGas index 2 multiplied by 100. Without kat_vitals it uses the legacy breathing airwayStatus value. Disabled/missing/uninitialized readings stay N/A. KAT airway obstruction/occlusion, chest injury, pneumothorax/tension/hemopneumothorax, airway adjuncts and chest seals are included in read-only details. ACM reads RespirationRate and ACE spo2 plus airway/chest states, hemothorax fluid and patient-wide internal bleeding. It adds clotted/wrapped wounds and honors ACM splint status. BP/HR/hemorrhage continue through the installed ACE-compatible values/API, allowing the mods' overrides to supply their own vitals. Existing external bleeding plus ACM internal bleeding states drive the bleeding indicator.

Provider labels KAT/ACM are accepted by the bounded wire validator and displayed in the existing card/detail UI. Both retain the ACE-style body diagram, active-bleeding text and read-only controls. SpO2 appears in torso detail without making an otherwise healthy torso look injured. No native treatment menu or treatment function is invoked. Existing patient-owner locality, squad membership filtering, reply validation, stale readings and MASCAL flow are unchanged.

Colors remain Fieldlink gameplay indicators, not actual mod triage tags. Black requires engine death. Unconsciousness/arrest and severe hemorrhage remain Red. KAT oxygen uses its configured unconscious threshold (inclusive); ACM uses oxygen below 80, with warning below 91, and its heart-rate/MAP critical bounds. KAT oxygen warning below 90, and respiratory warnings below 11/above 25 with critical below 6, are conservative Fieldlink display rules. Airway obstruction, tension chest injury and significant ACM chest blood accumulation also elevate indicators. A living arrest remains Red, unavailable readings do not imply apnea, and no medical state is changed. No full medication/laboratory simulation or PIR adapter was added.

Source provenance: user-supplied unpacked Reference/KAT (config version 3.2.0) and Reference/ACM (config version 1.4.8.1), read-only study of macro definitions, init/reset functions, vitals handlers and injury-list consumers. No source Git revision was available. No standalone whole-project license was found in the supplied snapshots; no third-party code/assets were copied. Independent adapter code reads the identified runtime variable interface. Key source SHA-256 hashes are recorded in work/medical139-reference-hashes.json.

Validation: 61 SQF-VM checks cover optional-provider selection, missing readings, respiratory threshold boundaries, wire providers and recoverable arrest colors. Extended Medical browser checks cover KAT/ACM labels, breathing, bleeding, anatomy, normal oxygen coloring, read-only controls and existing stale/MASCAL behavior; 8343 existing tablet checks passed. Reviewed the medical detail screenshot. Actual ACE-only, KAT, ACM, disabled-module, dedicated-server/JIP and mixed-owner behavior remain in Tablet-Support-QA.md. No Git metadata, commit, push or installed-mod changes.


Package validation: HEMTT exited 0 for 0.1.0.139, compiled 279 SQF files and built 11 PBOs. All 14 entries checksum-verified in .hemttout/Fieldlink-0.1.0.139.zip. Packed HTML matches the browser-tested source. Existing lint warnings remain; runtime medical-mod and multiplayer validation is pending. No installed mod was replaced.
