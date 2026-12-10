# Fieldlink hacking

Updated in 0.1.0.57. Build and offline tests are not dedicated-server validation.

## Player workflow

Carry the Fieldlink Signal Tool. Its rebindable Open / move Signal Tool control defaults to Ctrl+Shift+G. Near eligible equipment, the on-screen action selects the task. Complete the randomly selected enabled minigame before the shared time limit. Closing the attempt, leaving range, losing the tool, entering a vehicle or becoming unable to communicate cancels it. Wrong answers and expiry count as failures, separately from cancellation.

Jammers retain their friendly-side permissions and nearby per-player unlocks. Hacking access is within five meters of the nearest point on the object bounding box. Tower anchors replicate the actual tower bounds and orientation for the same check on clients and server. Ordinary non-hacking jammer interactions retain their existing reach.

## Minigames and CBA settings

Configure Addons > Fieldlink > Jamming, server/mission enforced:

- Enable circuit routing, signal tuning, sequence capture, packet routing, timing locks. All five default enabled. If all are disabled, no new attempt starts; there is no implicit bypass.
- Existing hack time limit (15 seconds) and retry delay (5 seconds).
- Circuit grid 3-6 per side (default 4); optional dual outputs. Connect every output.
- Signal tuning tolerance 2-15 (default 5): maximize both frequency and bandwidth bars, then hold stable for 1.2 seconds.
- Sequence length 3-9 (default 5): watch four numbered pads flash, then repeat the sequence. Inputs during playback do not count.
- Packets 2-8 (default 4), seconds per packet 1-4 (default 2): click the indicated router to choose A, B or C before its moving packet reaches it. Wrong/blocked destinations fail.
- Timing locks 1-6 (default 3), window fraction 0.08-0.4 (default 0.2): press LOCK in the green portion of a 2.4-second sweep.

Settings are captured at attempt creation. Choose a time limit that accommodates the configured sequence playback, packet count/interval and timing locks. Short time limits intentionally make large puzzles harder and can make extreme combinations impractical. All moves, expiry, stable holds, packet arrivals and timing windows are checked on the server. A client never sends a success command.

## Hackable Relay Tower (Eden)

1. Place **Fieldlink > Hackable Relay Tower** within 100 meters of the desired eligible tower.
2. The nearest discovered, living tower is selected automatically, including built-in terrain towers. No direct synchronization to a terrain object is needed.
3. Set **Recovery time (minutes)**, 5-120, default 10, or **Disable for rest of mission**.
4. Name the module if scripts need to reference it.

Without a Tower Hack module, a tower cannot be player-hacked and still relays normally. Duplicate modules bind to the existing access anchor and retain the first configuration. The server RPT identifies the selected tower and position; a missing eligible tower is reported there.

Successful shutdown disables that relay for everyone. Other valid relay paths still work. For timed shutdowns, an opposing, non-allied side can complete a restoration hack early. Same-side and allied players cannot restore their own sabotage. Timer recovery restores automatically. Mission-long shutdowns prohibit both automatic and player restoration; Zeus or server scripts may override. A destroyed tower does not become operational because its timer expires.

## Tower Toggle (Zeus)

Place **Fieldlink > Tower Toggle** within 100 meters of an eligible registered tower. It flips the current operational-disable flag, reports the tower class/state to Zeus, clears old recovery deadlines and removes its module. This is independent of player-hackable designation. A Zeus shutdown remains until Zeus or a script restores it; it does not inherit an old timer.

## Communication Intel

### Eden

Place **Communication Intel**, enter Title and Contents, and synchronize it to a **Hacking Event** module. The event is the input; intel is a reward. Use <br/> for paragraph breaks.

For jammers: Configure Jammer -> Hacking Event -> Communication Intel. The Configure Jammer module must also be synchronized to the actual jammer. For towers: Hackable Relay Tower -> Hacking Event -> Communication Intel. Select Hack succeeded (or another desired actor-driven event). An optional trigger can also be synchronized to the event module.

When the selected event occurs, the responsible player's exact side receives the record. Repeated events do not duplicate the record. Timer/Zeus events without a responsible player do not award side-specific intel. Multiple sources may share one event/reward; the first matching event unlocks it, not completion of all sources.

Migration from 56: rewire Eden Communication Intel modules from objects to Hacking Event modules. Direct-object intel remains available through Zeus.

### Zeus

Drop **Attach Communication Intel** on an editable object, enter the title and contents, then Save. The placement module deletes itself. The authoring dialog is separate from the player handset; players recover the record by completing a minigame in the Signal Tool.

Objects can be crates, props or vehicles. People, logic modules and triggers are not intel containers. Success unlocks the record for the hacker's exact side, not allied sides. Delivery includes late joiners and respawns, updates existing local records without adding duplicates and remains available even if the source object is subsequently removed. Mission restart resets unlocks. Text remains on the server until a side has earned it. Records appear under **Communication Intel** on the map diary.

## Hacking Event module

1. Place **Hacking Event** and select success, failure, cancellation, tower disabled or tower restored.
2. Synchronize it to the target object, its **Configure Jammer** module, or its **Hackable Relay Tower** module.
3. Synchronize a Communication Intel module as a reward and/or a normal trigger as an output. Use **Server Only** for server mission logic. Set Repeatable if each occurrence should activate it again.
4. Keep the normal trigger's On Activation / On Deactivation code or synchronized task/module connections.

Communication Intel is an output, not the event source. Fieldlink owns the linked trigger condition, activation selector and timeout. It preserves activation/deactivation statements and the Repeatable flag. This is not an additional condition combined with an existing area condition. If conditional gating is needed, use the scripting hooks instead. Trigger events are queued so successive events can produce separate repeat activations. Non-repeatable triggers activate once. Cancellation does not also emit a failure event.

For a terrain tower: Tower Hack module -> Hacking Event module -> trigger. No direct tower sync.

## Server scripting interfaces

Use the Tower Hack module's bound access object after initialization:

```sqf
private _target = towerModule_1 getVariable ["fieldlink_hacking_target", objNull];
```

Examples for a trigger Condition (server evaluation):

```sqf
// This tower has been successfully hacked at least once.
((towerModule_1 getVariable ["fieldlink_hacking_target", objNull])
    getVariable ["fieldlink_hacking_successCount", 0]) > 0

// This tower is currently disabled.
(towerModule_1 getVariable ["fieldlink_hacking_target", objNull])
    getVariable ["fieldlink_hacking_disabled", false]

// Any failed attempt on a jammer named jammer_1.
(jammer_1 getVariable ["fieldlink_hacking_failureCount", 0]) > 0
```

Counters on the target: fieldlink_hacking_successCount, fieldlink_hacking_failureCount, fieldlink_hacking_cancelCount, fieldlink_hacking_disabledCount, fieldlink_hacking_restoredCount. Last event: fieldlink_hacking_lastEvent = [event, playerOrNull, side, serverTime, reason]. Counters are mission-local and replicated; compare against a saved counter for repeatable scripted conditions.

CBA server-local event:

```sqf
["fieldlink_hacking_event", {
    params ["_target", "_event", "_player", "_side", "_reason"];
    // Contract/objective integration belongs to the consuming mission/framework.
}] call CBA_fnc_addEventHandler;
```

Server-only tower control, accepting a registered tower, its access anchor or Tower Hack module:

```sqf
// Disable for ten minutes.
[towerModule_1, true, false, 600] call fieldlink_fnc_jamming_towerSet;

// Disable until Zeus or script overrides, with no player restoration.
[towerModule_1, true, true, 0] call fieldlink_fnc_jamming_towerSet;

// Restore and cancel any old recovery deadline.
[towerModule_1, false] call fieldlink_fnc_jamming_towerSet;
```

A script shutdown with no responsible player has no opposing side and therefore no player restoration. Supply the responsible player as the fifth parameter if that distinction is needed. The optional sixth parameter is a reason label. Event emission reports state transitions, not repeated requests for the same state.

## Validation and pending tests

Offline: 800 circuit generation checks from the prior pass, 100 runs of each new minigame, tower permission/recovery checks, side intel delivery/JIP selection, success/failure/cancel counters, event filtering and queued repeatable-trigger pulses. Engine time, network delivery, side relations and trigger activation are stubbed where SQF-VM lacks them. This does not prove runtime locality, synchronized task activation, UI input or real JIP diary behavior.

In-game: force each enabled game individually; check timeout/cancel; test both tower recovery modes and opposite-side restoration; confirm actual relayed audio stops/returns; use Zeus toggle during a pending timer; collect intel with two same-side players plus another side; reconnect/respawn; test Eden and Zeus authoring; connect events to one-shot and repeatable triggers and task modules on a dedicated server.

Implementation remains in addons/jamming; addons/radios only consumes the tower-disable flag in relay tick and diagnostics. No DLL/protocol change. No signal scraping, captured-radio configuration, vehicle driving/weapons control or Gilded Front runtime dependency.

## Engine references

- [Trigger statements and locality](https://community.bistudio.com/wiki/setTriggerStatements)
- [Trigger activation and locality](https://community.bistudio.com/wiki/setTriggerActivation)
- [Diary record creation](https://community.bistudio.com/wiki/createDiaryRecord)
- [Diary record updates](https://community.bistudio.com/wiki/setDiaryRecordText)
- [Object creation and logic units](https://community.bistudio.com/wiki/createVehicle)

Zeus placement is handled on the placing curator through CuratorObjectPlaced. Module logic ownership is not used to decide which player opens configuration. Ordinary jammer access remains gated; curator setup only grants the explicit target configuration session.


## Repositioning jammer crates

Use the scroll-wheel Move jammer action on an accessible crate while on foot. The same friendly-side or successful-hack access rules apply. Vehicle jammers are excluded. A closed local preview follows your aim. Ctrl+Left/Right rotates, Ctrl+Enter confirms, and Ctrl+Backspace cancels; all four bindings are changeable under Fieldlink Jamming addon controls. Nearby top-facing support is required; visually judge whether the crate fits.

Movement stops transmission immediately and preserves range, band, direction, ownership, intel and event references on the original object. Confirmation and cancellation both leave it closed and off. Reopen and initiate jamming to warm up again. Cancellation restores the original position. Death, incapacitation, entering a vehicle, side changes and disconnected/expired movement sessions also roll back. Other players cannot operate or move the locked crate during placement. The preview is visible only to the mover. This does not attach crates to moving vehicles; existing cargo loading remains the transport method.


## Plain jammer ownership

A jammer object placed directly in Eden or Zeus starts unclaimed. Any side may use it. Its first successful operation (opening, moving or loading) assigns it to that player's side, checked on the server. Looking at the action menu does not claim it. Cancelling movement does not undo ownership. Existing friendly-side access and enemy hacking rules apply after claiming.

An Eden jammer module overrides this with its Friendly access setting (default no friendly side). A Zeus Place/configure jammer module locks it for everyone outside the curator configuration session. These module-configured objects cannot be claimed through ordinary use. Restart the mission with the updated build to test fresh objects; previously assigned ownership remains unchanged.

Jammer placement sets the static terminal ASL reference directly on the detected supporting surface, without a raw bounding-box offset. Preview and final placement share this operation. Successful placement logs support and final ASL to the server RPT for grounding diagnostics.

## Target picker (0.1.0.83)

The Hacking app lists distinct local names (Jammer, Tower or Intel item plus a stable number). Only actionable targets within five meters appear. Unclaimed, friendly/allied-access and already-unlocked jammers are excluded; side-unlocked intel and unavailable tower operations are excluded. Select a row to mark that object in the world, then Select Target to enter its hacking screen. Selection never silently falls back to another object. The server checks eligibility and range on begin, input, ongoing attempts and success. Leaving range cancels. Target numbers are local identification aids, not shared mission identifiers. No side labels or unrecovered intel contents are exposed.

Timing locks (0.1.0.84): the bar sweeps back and forth. Each round selects a different speed and stationary left/middle/right target zone after a successful lock. One-way sweep duration is 1.8, 2.4 or 3 seconds. Existing CBA window, lock count and shared timer remain unchanged. Server owns selection and hit validation.

## Preparation and mistakes (0.1.0.85)

Every puzzle starts after a three-second countdown, with its full configured timer remaining. Input and automatic progression are blocked during preparation. Configure Addons / Fieldlink / Jamming provides separate 0-3 mistake allowances for Sequence capture, Packet routing and Timing locks, server-enforced and applied to new attempts. Default zero preserves first-error failure. An allowance of three fails on mistake four. Recoverable errors retry the current sequence input, packet or lock without progress or timer extension. The screen shows remaining allowances. Timeout always fails. Sequence playback uses independent amber indicators and disabled input pads.

## Smooth sweeps and physical intel (0.1.0.86)

Timing locks accelerate/decelerate smoothly within a sweep using a shared server/client trajectory. Physical Communication Intel targets have simulation disabled globally when registered, including vehicle targets; reward-only modules are excluded. They remain frozen after recovery. Hacking remains available. Collision and non-Fieldlink pickup/inventory restrictions require runtime verification on the chosen object and mod set.

Build 87 restores direct Eden synchronization: Communication Intel may sync directly to physical objects to register them as stationary hacking targets. Linking it to a Hacking Event module still supplies an event reward. Modules, triggers and units are not converted into physical targets.


## Audio Communication Intel (0.1.0.88)

Place supported OGG, WAV or WSS files in the mission folder, for example `audio/briefing.ogg`. Open the Communication Intel module attributes and choose Audio recording. Accepting the attributes saves the discovered audio catalogue for Zeus as well. Refresh attributes after adding or renaming files. None keeps text-only intel. The module supports both direct object synchronization and Hacking Event rewards.

Arma's documented `$mission` enumeration is available in Eden/preview, not promised for packed multiplayer missions. The Zeus Attach Communication Intel editor therefore uses the saved Eden catalogue and mission CfgSounds paths. A mission can also list files in description.ext:

```cpp
FieldlinkIntelAudioFiles[] = {"audio/briefing.ogg", "audio/distress.ogg"};
```

Zeus may type a mission-relative path directly. Supported file extensions are not a guarantee that every encoding will play; use Arma-compatible audio. The file must be included in the mission distributed to players. [Engine enumeration documentation](https://community.bistudio.com/wiki/addonFiles).

Zeus can instead press Record transmission, speak, then Stop recording (automatic stop at 30 seconds). Wait for Recording ready and Save Intel. The configured Fieldlink microphone is used, with live proximity/radio transmission suppressed during explicit capture. A connected Fieldlink voice audio session and the build 88 DLL are required. The completed recording is stored on the mission server and replayed through Fieldlink's radio filter. Cancel discards the unsaved attachment. Recording data is mission-lifetime only, not a saved mission audio file. Mission-file playback does not add a radio effect; author that effect into the file if wanted.

First recovery autoplays for the finder only. All players on the unlocking side receive Play recording and Stop in the existing Communication Intel diary subject. Playback is private and the server checks current-side access on every request. Late joiners and respawns receive replay access without automatic playback. Another player may listen concurrently. Replay replaces the listener's current intel playback; it does not require carrying a Signal Tool after the intel has been unlocked.

Runtime test: put one text-only and one audio intel laptop in Eden; hack the audio laptop with two same-side players present. Only the finder should hear autoplay. Both should be able to use their diary independently. Check enemy denial, joining after recovery, respawn, event-module awards, Zeus mission selection and a short Zeus recording. Check Stop, cancel during recording/upload, and a 30-second recording. Native/build checks do not establish these in-game behaviors.


## Physical intel interactions (build 94)

Eden- and Zeus-attached physical intel objects keep collision and Signal Tool hacking, but normal scripted actions and inventory access are blocked. Optional ACE carry, drag, cargo loading and common target interactions are blocked too. Protection applies on each machine and to late joiners; reward-only logic modules are excluded. It remains after recovery. Inventory contents are preserved, not cleared. Newly added scripted actions are removed on a 0.25-second pass. Arbitrary mission scripts can still explicitly mutate objects.

Engine inventory locking uses the local-effect [lockInventory command](https://community.bistudio.com/wiki/lockInventory), so server-only simulation changes are insufficient. Dedicated-server and ACE runtime validation remain pending for build 94.
