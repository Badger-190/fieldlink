## 2026-12-20: Build 253 release checkpoint

User authorized commit, push and Workshop publication of the accumulated builds 237-253. User confirms the stuttering is gone in the local build 253 test after stations switched to the existing MusicClient sender. Dedicated-server/JIP acceptance remains pending; no claim of dedicated validation is made. Regular music/acoustics regression tests, concurrent station/player sources, native suite and 90 SQF checks passed; signed HEMTT release validation passed (13 PBOs with 13 signatures, 458 SQF files, model.cfg excluded). Source checkpoint aa0f037 pushed to origin/Dev. HEMTT confirmed successful publication of 0.1.0.253 to existing Workshop item 3854082067 on 2026-12-20. The separate phone-model authoring notes are outside this checkpoint. AGENTS.md now records the reuse-first implementation rule.

## 2026-12-20: Stations reuse the music client sender (0.1.0.253)

Replaced StationService's separate sending thread/loop and broadcastFrameDue clock with server-source instances of the existing MusicClient. Both regular music and stations call the same sendSource implementation with the existing regular-music deadline rule. Regular player transport preserves its connected check, source take, audio sequence, packet construction and send order. Station callbacks provide the server-owned file/announcement mix and existing tuned-receiver relay delivery. No additional player connections, client music folders or playback devices are used by station instances.

StationService now owns only catalog/configuration, announcement mixing and listening policy. Removed its obsolete loop/start/running state. Removal/reset joins shared senders outside the registry mutex, with generation tokens guarding station-ID reuse. Host player music and station sources are separate instances of the same implementation. Receiver rendering, buffering, acoustics, native music decoder and relay delivery are unchanged. Default-off audio diagnostics remain; sender ticks are now summed per source.

Ownership: shared sender remains addons/speaker/native/music_client.hpp; station source policy remains addons/broadcast/native/station_service.hpp. No new folders. Native tests extended for simultaneous stations plus regular player music and repeated remove/recreate teardown. Validation: 90 SQF checks, native broadcast concurrency/lifecycle tests, regular-music/acoustics tests and the full native suite passed. HEMTT check and warning-free build passed (458 SQF files, 13 PBOs). Shared sender call sites and obsolete-loop removal verified. Live dedicated/JIP, announcements, hosted music and dropouts still need acceptance. No Workshop changes, commit, push or publication.

## 2026-12-20: Broadcast sender clock and buffer diagnostics (0.1.0.252)

Compared the new station worker with the existing MusicClient sender. Station sleeps were relative to each iteration and could accumulate wakeup overshoot; regular music advances its original 20 ms clock, resetting only when more than 100 ms behind. Broadcasts now use that same pacing with a 2 ms poll. No changes to regular sender, music decoder, receiver buffer policy, acoustic filters or routing. This addresses a plausible audio-dropout mechanism, not a confirmed runtime fix.

Added broadcast native counters (ticks, long-delay resets, peak lateness, emitted frames, empty playing-source reads and worker errors). SQF polls those on servers and existing music receiver counters on clients every five seconds only with Enable RPT Debug enabled. RPT names buffer starvation and device underruns and shows receiver deltas. Hosted instances report both. Empty source reads include loading/end-of-track; receiver counters aggregate all music; audio-host backend may not expose device underruns. No new folders; station implementation remains addons/broadcast.

Validation: 75 broadcast/diagnostic and 15 speaker SQF checks passed; HEMTT check passed. Native broadcast integration, full regression suite and regular-music/acoustics tests passed. Warning-free HEMTT build passed (458 SQF files, 13 PBOs); packed diagnostics verified. New deterministic pacing checks cover irregular wakeups for 60 seconds and bounded recovery after a long stall. Pending live test: same broadcast clip with RPT Debug, continued regular music, announcements/ducking, stop/resume and multiplayer streaming. No Workshop change, commit, push or publication.

## 2026-12-20: Speaker work reduction and section timing (0.1.0.251)

Build 250 hosted RPT showed speaker updates averaging roughly 10-13 ms and peaking at 23 ms, while broadcast updates peaked around 2 ms. One 23 ms speaker sample coincided with a focused frame gap. This identifies overhead, not a proven cause of every recurring hitch. A separate save_commit extension warning lasted 1,033 ms; that persistence stall is outside this change.

Speaker discovery now uses a per-machine object registry, a filtered EntityCreated handler deferred one frame, and a single startup catch-up. Deleted references are pruned; dead vehicles remain registered for revival. Removed recurring vehicles/allMissionObjects discovery from the quarter-second tick. Untouched receivers skip source/policy/cabin/native-grant work. Any source history, playing/stream flag or broadcast frequency keeps the original full path, including paused, stopped and previously used devices. Seat transfer still runs first; human-player filtering is shared for the server pass. Audio, propagation, music decoding, acoustics and native binaries are unchanged.

Added default-off RPT timings for registry maintenance, seat handling, grants, interactions, occlusion, local playback and panel refresh. A ten-second debug-only work summary includes object, skipped and active counts. Ownership remains addons/speaker; no new folders.

Validation: 15 production-SQF registry/fast-path checks and 68 broadcast checks passed, plus HEMTT check and warning-free build (457 SQF files, 13 PBOs). Packed registry, fast path and timing verified. Runtime acceptance pending: Eden/Zeus/spawned/JIP speaker and vehicle interactions, play/pause/stop/reconnect, belt seat transfer, broadcast tuning, destruction/revival and focused stutter comparison. No Workshop changes, commit, push or publication.

## 2026-12-19: Manual listener station scans (0.1.0.250)

Radio Stations now has an explicit Scan button. Each client starts with an empty mission-local snapshot; opening, closing and periodic panel refresh do not discover stations. Scan replaces that player's results with named stations in range of the selected receiver. Results contain name/frequency only and persist across receiver panels for this mission. Manual frequency tuning remains available. No profile persistence or shared-player discovery state was introduced.

Replaced recurring nearby-object searches for hub interactions with idempotent binding against the existing server-published station registry. Registration remains event-driven with one startup catch-up. Playback, reception checks, server station operation, SR assignment and native audio are unchanged. The previous list refresh and proximity search are not proven causes of the five-second stutter; build 249 timing diagnostics remain available behind default-off Enable RPT Debug.

Validation: 68 broadcast checks, HEMTT check and warning-free build passed (455 SQF files, 13 PBOs). Runtime checks: independent clients start empty; Scan finds stations; newly created stations require another scan; reopening preserves results; tuning/continuous playback and Eden/Zeus/JIP interactions still work. No Workshop changes, commit, push or publication.

## 2026-12-19: Broader stutter diagnostics (0.1.0.249)

User confirms SR assignment works in 248; the roughly five-second stutter persists. Hosted RPT `Arma3_x64_2026-12-19_22-55-41.rpt` shows broadcast peaks around 1-2 ms, physical-radio updates around 3 ms and low minimum FPS without a corresponding measured slow broadcast section. No proven remaining cause. SR assignment/recovery and audio behavior were left unchanged.

Moved the shared timing aggregator from broadcast into main and removed its obsolete broadcast function/registration. Added measurements around complete voice client/server, radio client/server/UI, tower/vehicle/world-radio/scan/interactions and speaker callbacks, plus RF policy setup and native radio-path retrieval. Existing callback arguments, cadence and processing are preserved. The existing Enable RPT Debug callback attaches an EachFrame gap monitor only while enabled; disabling removes it. Gaps at least 50 ms log frame, focus, server role and FPS, throttled to once per second. Shared section timing remains off by default, with >=10 ms slow reports and ten-second summaries. Scheduled RF elapsed measurements can include scheduler delay and must not be read as single-frame CPU time.

Validation: 62 broadcast/diagnostic checks passed, including debug-off behavior, throttling, frame-gap initialization and reporting. HEMTT check and warning-free build passed (454 SQF files, 13 PBOs). Packed shared timing and old-helper removal verified; packaged native binaries match existing include files. Need a focused, local-hosted reproduction with RPT debug enabled to correlate frame gaps and section peaks. This update is diagnostic, not a claimed stutter fix. No native audio rebuild, Workshop changes, deployment, commit, push or publication.

## 2026-12-19: Physical-radio discovery and assignment retry recovery (0.1.0.248)

Evidence: hosted-local build 247 RPT `Arma3_x64_2026-12-19_22-46-43.rpt` shows broadcast tick peaks around 1-2 ms and repeated SR reservation retries for the same identity, with the prototype still in server inventory. A separate physical-radio discovery worker still ran every five seconds and reported roughly 166-191 ms scheduled elapsed time. That duration includes yields and is not a measured single-frame stall; the stutter cause and SR callback state were not conclusively established by the existing log.

Removed the physical-radio five-second recovery sweep. Existing stations/holders/backpacks receive one scheduled startup catch-up; a filtered EntityCreated handler is installed first for subsequent creations. World updates prune deleted objects and deduplicate candidates, preserving dropped/dead-player radios and handset/audio routing. Startup diagnostics now separate individual query duration from scheduled elapsed time.

Fixed a reproducible completed-but-missing assignment retry deadlock: the client requests retirement instead of ACKing the absent identity forever. The server validates sender and matching pending identity, requires the prototype present and old identity absent from that unit, then clears only the pending reservation. Old radio state remains reserved, so the next allocation uses a fresh identity and delayed responses cannot duplicate a dropped radio. Added throttled delivery/deferred diagnostics behind existing default-off RPT Debug. LR backpack assignment, recipient checks and audio code remain unchanged.

Validation: 33 assignment/login, 63 physical-radio and 57 broadcast checks passed (153 total), including forged/stale retirement rejection, old-identity preservation, fresh replacement, hosted replies and event-driven discovery regression. Warning-free HEMTT build passed (453 SQF files, 13 PBOs). Packed discovery/assignment changes verified; packaged native binaries match existing include files. Requires another local-hosted test for SR assignment, stutters, dropped-radio interactions/audio and spawned stations; dedicated/JIP validation remains pending. No Workshop changes, deployment, commit, push or publication.

## 2026-12-19: Event-driven broadcast registration and timing (0.1.0.247)

Removed the recurring five-second allMissionObjects hub search and obsolete nextScan state. The server now subscribes to EntityCreated, filters for stock/derived communications hubs and defers registration one frame so creation-time setup can finish. A single startup catch-up covers Eden/pre-existing hubs. Registration remains idempotent and null-safe; the existing server registration on panel requests also remains. Nearby client interaction discovery is unchanged to preserve working ACE/fallback binding and late ACE availability.

Added debug-only timing aggregation for startup discovery, registration, nearby actions, per-station updates, server updates, panel updates, individual request types and the total broadcast tick. Enable RPT Debug under Fieldlink Debug on the relevant machine. Samples at least 10 ms produce SLOW reports, capped at one per section per two seconds; recurring sections report count/average/peak every ten seconds. Timing storage/formatting/logging is skipped with debug off (the default). Existing 0.5-second state updates, native audio code, playback, routing and acoustic processing are unchanged.

Validation: 57 SQF-VM checks passed, including creation filtering/deferment, duplicate registration, deletion before callback, default-off timing, slow-report throttling and summary counts; source checks prevent recurring discovery from returning to the tick. Warning-free HEMTT build passed (453 SQF files, 13 PBOs). Packed event registration/timing verified; packaged native binaries match existing include files. Live Eden/Zeus/script-created station registration, dedicated/JIP behavior and stutter improvement remain unverified. Timings diagnose measured work, not proof that the old scan caused the reported stalls. No Workshop/deployment updates, commit, push or publication.

## 2026-12-19: Broadcast panel connection and refresh (0.1.0.246)

User confirmed the 245 station interaction appears, but the panel remained on Connecting after changing the server music folder and refreshing. The latest RPT confirms 245 in a hosted multiplayer Eden preview, with no broadcast script error; the exact runtime failure was not established from that log.

Implemented explicit local request/reply delivery for the hosted player while retaining authenticated RPC for remote clients. The panel stores its display handle, requests ownership immediately on opening and continues polling for catalog updates. Replies update connection state; a five-second timeout reports a missing server reply and continues retrying. Out-of-range requests and native refresh failures now return visible explanations. Refresh acknowledgement explains that tracks update automatically. Debug diagnostics remain behind Enable RPT Debug, off by default. No native audio changes.

Validation: 48 production-function SQF-VM checks passed, including host-local claims/replies, remote sender validation, stale-panel replies, refresh acknowledgement and interaction binding. Warning-free HEMTT build passed (452 SQF files, 13 PBOs); packed request/reply, display handling and timeout changes verified. Reopening the station, loading the MP3 library and refreshing after adding a track need in-game retesting; dedicated/JIP acceptance remains pending. No Workshop/deployment changes, commit, push or publication.

## 2026-12-19: Broadcast station interaction repair (0.1.0.245)

Station actions now bind from nearby client-side hub discovery before server audio processing, including stock and Fieldlink hubs. ACE actions use the interaction selection or model bounding centre, retry if ACE functions were not ready, and have a separate always-available scroll fallback. Independent local flags prevent duplicate actions. Station availability uses damage rather than the static prop's alive state consistently for interaction, control, broadcast gating and reception. Binding diagnostics respect Enable RPT Debug (off by default).

Validation: 39 SQF-VM checks passed, including delayed ACE availability, fallback/duplicate handling and destroyed-station visibility. Warning-free HEMTT build passed (451 SQF files, 13 PBOs), and the packed broadcast PBO contains the new binding and local discovery code. Live ACE/scroll interaction and dedicated/JIP testing remain required. Native audio processing and Workshop files are unchanged. No deployment, commit, push or publication.

## 2026-12-19: Broadcast hub inheritance correction (0.1.0.244)

The EMP opt-in patch for `RuggedTerminal_01_communications_hub_F` now explicitly retains its stock parent, `RuggedTerminal_Base_F`. The previous body-only declaration lost inherited vehicle fields and produced the reported missing `.side` error. The original hub and Fieldlink station variant retain EMP support. Parent identity was verified read-only against the installed Arma `props_f_decade.pbo`, `Objectives/config.bin`; extracted inspection files remain under ignored `work/`.

Validation: 34 broadcast checks and warning-free HEMTT build passed (451 SQF files, 13 PBOs). Derapified the packed broadcast config and verified that its hub parent matches the installed Arma parent, the derived station still inherits the hub, and the EMP flag remains. Arma restart and placement of both hub variants remain the runtime acceptance check. Native audio and model assets are unchanged; model.cfg exclusions remain enabled. No test-installation or Workshop updates, commit, push or publication.

## 2026-12-19: Exclude model configuration from packages (0.1.0.243)

Added global HEMTT `files.exclude` patterns for root/nested `model.cfg`, including mixed-case filenames. These are PBO packaging exclusions, not binarization exclusions: source configurations remain available to Binarize. The same project configuration is used by test builds and release/publish packaging. No addon/model source files were removed and native audio binaries were not rebuilt.

Validation: warning-free `hemtt build`, 451 SQF files and 13 PBOs. Inspected every PBO entry and loose output file: zero `model.cfg`. All six packaged P3D payload hashes match build 242 exactly; both source model.cfg hashes are unchanged. This verifies packaging/model preservation, not new gameplay acceptance.

For manual Steam Publisher uploads, use freshly generated packaged output. No Publisher-specific exclusion is needed. Old upload/staging folders and previously created archives retain their old PBOs until replaced with freshly built ones. For signed manual releases, generate the release output and select `.hemttout/release`; do not upload the repository source folder. Release/publish were not run for this change. No test-installation or Workshop changes, commit or push.

## 2026-12-19: Public broadcast stations (0.1.0.242)

`addons/broadcast/` owns the new server-operated station system, including its SQF/native implementation. Uses the base-game communications hub, plus `fieldlink_broadcast_terminal` with Eden attributes and Configure Broadcast Station for Zeus. Anyone can operate one station at a time through ACE/scroll/native UI. Public cross-side reception, first-use setup, server MP3 catalog, queue/pause/skip/repeat/shuffle, refresh, optional rebindable Ctrl+B microphone and ducking are implemented. Music continues independently of operator presence. Receiver tuning is available from the existing music UI. See [Broadcast Stations](../Systems/Broadcast-Stations.md).

Arcade is default; Realism adds cached scheduled terrain probes and in-band jammer attenuation. Damage/EMP use existing outage rules. Existing speaker output/obstruction/cabin/mute/AI policies remain in use. Ordinary voice, radio, intercom, phone and music processing are unchanged. Native type 14 carries only authorized presenter microphone audio; no new game-audio capture. Eight registered stations, 128 queued entries per station and the existing shared eight-emitter limit. Server library requires local MP3 files and Windows Media Foundation. Runtime queues do not survive mission restart. Custom models/separate antennas and internet radio remain deferred.

Validation: 34 SQF profile/authority/lease/queue/tuning checks; native server playback and announcement integration; existing full native voice/radio/intercom regression suite; 47 compatibility fixtures and 446-function guard audit. HEMTT build passed without warnings: 451 SQF files, 13 PBOs, output `.hemttout/build`. Native source/test headers are excluded from PBOs. Matching server/client native updates required.

Pending: Arma UI layout and interactions, Eden autoplay, Zeus targeting, dedicated/JIP/live announcements, cross-side listeners, station handoff, terrain performance, EMP/damage recovery and receiver regression scenarios in the multiplayer checklist. No test-copy or Workshop modification, commit, push or publication. Concurrent wired-phone model documentation is preserved below.

## 2026-12-19: Crows Zeus Additions startup compatibility (0.1.0.241)

Fixed a false TFAR detection caused by Crows Zeus Additions' optional crowsza_tfar patch. Only that exact case-insensitive identity is excluded from the TFAR token match. Actual TFAR, Crows EW, cTab, ACRE, TFAR Scribbles and Radio Setter still disable Fieldlink when co-loaded with CZA. No general CZA bypass was added.

Read-only reference/CZA version 2.2 configs and TFAR postInit show the adapter requires only crowsza_main and skips TFAR module registration when TFAR is absent. No reference code/assets copied. Existing default-off RPT detection diagnostics and native audio are unchanged.

Validation: 27 matcher/guard cases, 20 production config-discovery fixtures and 432 runtime-header checks passed. Includes all eight supplied CZA patch identities, uppercase adapter matching and CZA combined with each blocked mod family. HEMTT build passed without warnings (437 SQF files, 12 PBOs), output .hemttout/build. Runtime acceptance pending: restart Arma with CZA plus Fieldlink and confirm startup, radio/tablet operation and CZA modules; actual blocked mods must still produce the disable notice. No deployment, Workshop modification, commit, push or publication.

## 2026-12-18: Assignment retries and tablet login reporting (0.1.0.240)

Radio allocation now reuses a pending identity for each player/radio family instead of consuming another identity on every retry. Delivery acknowledgments remain pending until the server observes the issued identity, avoiding inventory-replication races. Client replacement is idempotent, preserves the original inventory location, restores the prototype if insertion fails, and ignores replies for an old character. Pool exhaustion and replacement failures provide actionable messages. Existing exhausted mission pools are not reclaimed; restart the mission after updating server and clients for a clean pool.

Tablet login and restore checks now return explicit errors for dead characters, a tablet missing from the server inventory, EMP-disabled tablets and rate-limited requests. Authenticated request/result diagnostics use Enable RPT Debug, off by default. Inventory and role authorization remain server-owned. The reported player's exact original failure cause remains unproven; these changes address identified retry and reporting defects. Native audio is unchanged.

Validation: 192 focused and existing regression checks passed, including 300 allocation retries, delayed replication, duplicate replies, inventory rollback, stale-character replies and login authorization. Compatibility audit covers 432 runtime function headers. HEMTT build passed without warnings (437 SQF files, 12 PBOs), output .hemttout/build. Pending runtime acceptance: dedicated/JIP/respawn, delayed kit loading and Arsenal, SR/LR transfer, tablet failure messages and successful retry. No test-copy or Workshop update, commit, push or publication.

## 2026-12-18: Placed-radio Zeus configuration (0.1.0.239)

Added Configure Placed Radio under Fieldlink Zeus modules. Drop it on an editable SR/LR handset station to use the existing fixed-radio editor, including compatible live Radio Net Plan channels, default PRI/ADD, default channel and monitored primary channels. Server-authenticated configuration validates curator access, target, session, band and revision before replacing the mission runtime plan and receiver profile. Stale edits are rejected; Cancel does not apply. Handset programming remains locked. All implementation stays in addons/radios, reusing the existing request/response and receiver paths. RPT diagnostics use the default-off option.

The user corrected speakers to radios during this task. The provisional speaker setup changes were removed; only the earlier compatibility-header edits remain in the speaker addon. Native audio code/binaries are unchanged. No new folders or dependencies.

Validation: 17 placed-radio Zeus authoring checks, 63 existing physical-radio checks, 39 compatibility checks and 430 guarded-function audit passed. HEMTT check/build passed without warnings (435 SQF files, 12 PBOs); output .hemttout/build. Pending: Zeus module target/UI, SR/LR live retuning with/without handset, dedicated/JIP and Eden regression. No test-copy or Workshop update, commit, push or publication.

## 2026-12-18: Deferred live internet radio

Added live internet radio stations to [Future features](../Future-Features.md), separate from player-operated broadcast stations. Planned station list/tuning alongside local songs, vehicle and portable-speaker playback, and existing volume/distance/personal mute behavior. Study Live Radio streaming before implementation; formats, buffering, reconnect and multiplayer synchronization remain open. Documentation only: no runtime, version, build or publication change.

## 2026-12-18: Extended incompatibility guard (0.1.0.238)

Extended intentional self-disable to Crows EW, TFAR classic/beta, ACRE, TFAR Scribbles and CHTR TFAR Radio Setter, retaining cTab detection. Each detected family has a readable reason in the mission-entry notice. Multiple patch identities are deduplicated. ACE alone remains allowed. Detection is per machine and all players/server must restart with compatible presets. Config entries can remain visible but runtime functions are inactive.

Replaced cTab-specific bootstrap names with compatibilityMatch/Check/Notice and generalized cached state. Local read-only CEW, TFAR, CHTR_TFAR_Setter and Reeveli_TFAR_Scribbles configs supplied addon identities; no source/assets copied. Existing audio code and binaries are unchanged. Fully renamed forks without known identities remain a detection limitation.

Validation: 39 matcher/guard/config checks, 429 runtime-header audit and 119 channel, placed-radio and intercom checks passed. HEMTT check/build passed without warnings (434 SQF files, 12 PBOs). Local output: .hemttout/build. Added COMP-05 to the multiplayer run sheet. Client/dedicated/JIP notice and inactive-runtime acceptance remain pending. No commit, push, publication, Workshop-copy change or test-copy deployment.

## 2026-12-18: Intentional cTab incompatibility (0.1.0.237)

Added a game-start cTab identity check in addons/main and a common guarded SQF function header across all 429 runtime functions. When cTab is present, Fieldlink returns before initializing audio/helpers, actions, modules or other systems. A mission-start client dialog explains removal/restart; dedicated diagnostics remain behind default-off RPT Debug. Config items can remain visible but do not operate. Detection is local to each machine, and matching presets remain necessary.

Read-only local CTAB snapshots expose cTab 2.2.2.5 and ctab_main 2.7.0.0; detection also covers cTab-prefixed fork tokens, function tags, mod metadata and cTab_settings. No reference code copied. Fully renamed forks without a cTab identity are not automatically recognizable. Native audio code/binaries are unchanged. See [compatibility behavior](../Systems/Compatibility.md).

Validation: 22 compatibility matcher/guard/config checks, 429 function-header audit, and 226 existing channel, placed-radio, EMP, intercom, jamming and PTT checks passed. HEMTT check/build passed without warnings (434 SQF files, 12 PBOs), with local output in .hemttout/build. Actual cTab/client/dedicated startup acceptance remains pending. No commit, push, Workshop update or test-copy deployment authorized for this change.

## 2026-12-18: Three-person multiplayer acceptance plan

Prepared [today's build-236 run sheet](Multiplayer-Test-2026-12-18.md) with role rotation, mission fixtures, core and extended acceptance cases, expected results, recording instructions and an attempt log. Historical trackers link to it; their older build requirements are superseded for this session. Full four-active-frequency concurrency requires more independent transmitters; three-person partial coverage is explicit. No tests are marked passed by this documentation update. No runtime code/build/version change, deployment or publication.

## 2026-12-18: Multiplayer checkpoint 0.1.0.236

Publication result: checkpoint commit c53dfc7 was pushed to origin/Dev. HEMTT publish completed successfully on December 18, 2026 and confirmed update of https://steamcommunity.com/sharedfiles/filedetails/?id=3854082067. Release contains 12 PBOs, 12 signatures and fieldlink_0.1.0.236.bikey; package inspection found no saves, reference directories or private signing keys. Archive: releases/fieldlink-0.1.0.236.zip. Existing Workshop metadata was preserved.

User authorized committing, pushing and publishing the accumulated Fieldlink work through build 236 as a checkpoint. This includes personal channel programming/monitoring, placed radios and handsets, vehicle intercom, propagation/jamming modes, EMP devices, Op Board planning, OrBat/slot provisioning, independent saves and custom equipment/UI integration. Detailed implementation history is retained below.

Current validation: 203 production channel, placed-radio, intercom, jamming and EMP checks passed. The existing native regression suite passed, including authenticated radio/scanner/handset, intercom, jamming and music routing. Signed release dry-run packaging passed without warnings (431 SQF files, 12 PBOs), targeting existing Workshop item 3854082067 and preserving its metadata. Runtime acceptance is still pending for multi-client/dedicated/JIP combinations; this checkpoint is not a claim that every system has passed multiplayer testing. Update clients and dedicated servers together. Source for the native extension and audio host, the native build script, and packaged native artifacts are included in the GitHub checkpoint. Private keys, saves, reference folders and work artifacts are excluded.

## 2026-12-17: Programmer monitored-channel counter (0.1.0.236)

Fixed Monitoring to count channel rows whose Monitor button is enabled, across every page in the displayed SR/LR family. Previously it counted deduplicated receiver frequencies, so several selected channels sharing a primary frequency/code displayed as one. Scanner frequency deduplication, audio routing and monitoring behavior are unchanged. Existing default-off diagnostics are unchanged; no new runtime subsystem was added.

Validation: all 36 production channel regression checks passed. Local HEMTT build passed without warnings (431 SQF files, 12 PBOs), output .hemttout/build. Pending in-game confirmation: count matches MON: ON rows, including channels sharing frequencies and selections on other pages. Workshop untouched; no deployment, commit, push or publication.

## 2026-12-17: Personal radio programmers and automatic monitoring (0.1.0.235)

Carried SR/LR programmers now list only personal channels, with ten initial slots, native Edit/Add controls and up to 128 channels per family. Radio Net Plan remains registered and functional for fixed/placed radio authoring; no mission modules were removed. Manual radio entry remains available and no longer silently overwrites a saved personal channel.

Monitor immediately toggles its visible state and automatically enables receive-only primary-frequency scanning. The last selected monitor across both families turns it off. Removed the separate Scan button, enable command and keybind. Existing native scanner arbitration and all four active receivers are unchanged. Editing a monitored channel preserves its monitoring selection. Programmer cache signatures are immutable strings and editing fields survive periodic redraws.

The active channel number/name appears in the programmer and transmit overlay, with a brief gameplay notice on channel changes. Pending server retunes are distinguished from acknowledged tuning and expire after five seconds. Explicit Save/Restore radio settings now includes personal SR/LR channel plans, monitor choices and selected identities; old snapshots without that data still restore radios. Existing encrypted file storage is used. New diagnostics obey default-off RPT Debug.

Validation: 36 production channel checks, 63 world-radio/handset checks, 13 Arsenal/Eden checks and 23 PTT UI checks passed (135 total). HEMTT check/build passed without warnings: 431 SQF files, 12 PBOs. Local artifact is .hemttout/build, not the Workshop copy. Native audio DLL SHA256 remains EB6B88A32C361390E2496A6BB2B977CFD598622E6D4E9782CCBC7D7CA143EBC1. Pending Arma/dedicated checks: native UI scaling, rapid Monitor clicks, edit/paging, save/restore/reconnect, delayed retune feedback and fixed/placed Radio Net Plan regression. No commit, push, deployment or publication.

## 2026-12-17: EMP device configuration and visible pulses (0.1.0.234)

Corrected the EMP screen flash being overwritten by its notification and the Zeus effect gate using the player's body instead of the viewing camera. Increased EMP blast gain fourfold and added original local blue-light/refraction/expanding-sphere effects using base-game assets, with automatic cleanup. No CEW effect code or additional sounds copied. Existing voice/music processing and native binaries are unchanged.

Synced Eden devices now default to player activation; existing saved modules can retain their old checkbox value. ACE binds directly to the object's root, uses its bounding center, retries initialization briefly if ACE is not ready, and remains idempotent alongside the scroll action. Zeus distinguishes Fire EMP from Create device and explains how to activate a configured device. Source vehicles, occupants and attached equipment are protected from their own pulse; resistance against external pulses is unchanged.

Added inherited CfgVehicles fields lf_isEMP, lf_emp_range and lf_emp_strength. Original functions remain in addons/emp; register initializes config devices at startup and creation without periodic discovery. activate accepts a module or registered device, resolves its controller and retains cooldown/one-shot validation. Documented server script activation and explicit direct-pulse protection lists in docs/Systems/EMP.md. Registration errors respect default-off RPT Debug.

Validation: 76 production EMP checks passed, including config inheritance, activation, exclusions, interaction visibility and idempotence. Warning-free HEMTT check/build (431 SQF, 12 PBOs). Audio DLL matches build 232/233. Pending Arma validation: actual particle visibility/daylight, loudness at different distances, Zeus camera, ACE/non-ACE and JIP device actions, trigger/config-device activation and vehicle self-protection. Workshop untouched; no commit, push or publication.

## 2026-12-17: Configurable EMP outages (0.1.0.233)

Added `addons/emp/` for server-authoritative EMP pulses, recovery, Eden/Zeus modules, device interactions and client effects. Realism defaults to repairable vehicles and timed equipment outages; Arcade keeps items and uses a shared timer. Category resistance settings, inherited class fields and per-object overrides support immunity, separate intercom resistance and permanent zero-time outages. Eden trigger/hacking/player activation and Zeus pulse/device/protection panels share server validation and cooldowns.

Existing Fieldlink systems now query availability: carried/mounted/placed radios and handsets, intercom, phones/tablets/signal tools/programmers, speakers, jammers, boosters, towers and rescue beacons. Data/tuning remain. Normal inventory transfers and deploy/pack conversions retain faults. Vehicle damage is applied by its owner and recovery requires acknowledgement and normal repair, without healing unrelated battle damage. Per-machine sensor shutdown/restoration and common personal-electronics checks are included. Arbitrary third-party electronics/custom engine features require adapters; unnumbered duplicate items share class-level fault state. See [EMP behavior, configuration and compatibility boundary](../Systems/EMP.md).

Native audio/DSP code and binaries were not changed. Existing playback paths are gated only during EMP faults. Four CC0 effects use explicit local playback, with credits in addons/emp/CREDITS.md and LICENSE. Read-only extracted CEW EMP version 2.8 informed the design; no CEW source copied, and unsupported/ambiguous sound mappings were excluded.

Validation: 59 production EMP checks and 100 existing world-radio/intercom/channel checks passed with explicit engine/network shims. The full existing native regression executable passed. HEMTT check/build passed without warnings (429 SQF, 12 PBOs). Local build DLL SHA256 remains EB6B88A32C361390E2496A6BB2B977CFD598622E6D4E9782CCBC7D7CA143EBC1. Build is not runtime evidence. Arma was closed during packaging. Pending Friday: editor/Zeus/hack activation, ACE and vanilla repairs, JIP/locality, gear conversions and dense-world pulse performance. No Workshop changes, commit, push or publication.

## 2026-12-17: Receiver-based Realism and Arcade jamming (0.1.0.232)

User confirmed build 231 restored placed-radio interactions and stopped the reported stuttering. Its working audio is the baseline for this change.

Added server-authoritative Fieldlink Jamming > Reception settings: Realism (default), Arcade, and strength 0 to 2 (default 1). Realism compares incoming quality against cumulative receiver interference, using frequency-aware terrain/environment shielding; Arcade uses the strongest distance/directional footprint with soft edges and no terrain probes. Interference transitions use an elapsed-time envelope. Removed the old transmitter-to-receiver line-crossing jammer model. Existing bands, warm-up, hacking, transport behavior and controls remain. Friendly immunity, idle hiss and advanced power controls are deferred.

Jamming owns the new scheduled propagation worker in addons/jamming/functions. Native caches are bounded, refresh at two seconds/three metres, and accept at most four requested probes per worker. Jammer positions now include altitude; scripts and native DLL must be updated together. Updated all registration, transport and destruction bridge callers. Performance diagnostics remain behind default-off RPT debug. Audio playback/DSP, proximity, music, intercom and physical-radio routing were not changed; no echoes were added.

Validation: full native automated suite passed, including authenticated receiver/tower jamming, shielding/cache/mode switching and existing music/voice/handset regressions. Eight scheduled jamming checks plus 105 world-radio/intercom/RF checks passed with engine shims. HEMTT check/build passed without warnings (402 SQF, 11 PBOs). Arma was closed before native staging and local test packaging. In-game Realism shielding, balance, dedicated/JIP behavior and frame-time measurements remain pending for Friday. No Workshop changes, commit, push or publication.

Reference: read-only extracted TRE jamming 1.1.0.1, no upstream revision available; receiver sampling and caching informed an original implementation, with no third-party code copied. See [jamming behavior and test plan](../Systems/Jamming.md).

## 2026-12-17: Station action initialization and bounded discovery (0.1.0.231)

User's build-230 recording confirms successful carried-to-placed radio reception after disabling the jammer, but no ACE handset action on either station and reported stutters. Latest RPT confirms all loaded Fieldlink PBOs are 230; it has no timing measurements establishing the stutter source. Audio routing, native binaries, speaker processing, tuning and transmit/receive cadence are unchanged.

Removed the station's replacement EventHandlers.init, which bypassed inherited CBA initialization used by ACE to compile menus. Registration now uses Extended_Init_EventHandlers. Removed the obsolete config ACE action and bind one local action per nearby station through ACE's public addActionToObject, which explicitly compiles the class menu. The action uses the model's interaction selection (bounding center fallback), does not wait for server emitter metadata, and is idempotent across repeated discovery. Stations also offer a scroll action with ACE loaded. Existing server ownership, distance, destruction and occupied-handset checks remain.

Moved five allMissionObjects searches from the unscheduled 0.5-second worldTick into a scheduled five-second recovery scan with a yield between queries. EntityCreated adds eligible radios/holders on the next frame; registered stations and live/dead unit inventory still update at the existing 0.5-second cadence. Discovery merges creation events and prunes deleted references. New radios/worldDiscover owns this work; no new folder or dependency. This removes a repeated frame-blocking workload but does not establish that it was the sole stutter cause. Default-off RPT debug now reports discovery elapsed time, peak world-update milliseconds, RF-path elapsed time and minimum FPS. Scheduled elapsed time includes scheduler waits and is not pure CPU time.

Validation: 63 production world-radio checks (plus static guards against broad discovery in worldTick and replacement init), 20 intercom checks and 22 terrain/environment regressions passed. New tests cover per-instance action idempotence, metadata-independent availability, destroyed/mounted/busy gating, event/recovery discovery, scheduler boundary and deletion. Engine APIs are shimmed. Warning-free HEMTT check and build passed (401 SQF, 11 PBOs). Local .hemttout/build is 231; packed radio version and unchanged build-230 audio DLL SHA256 verified. Arma was closed before rebuilding. In-game ACE visibility, dedicated/JIP action setup, table/ground placement and measured frame-time improvement remain pending. No Workshop changes, commit, push or publication.

Source investigation: read-only ACE3 master interact_menu/XEH_preInit.sqf, fnc_addActionToObject.sqf and fnc_renderBaseMenu.sqf, accessed 2026-12-17. ACE installs menu compilation through CBA's All/init class handler; per-object registration compiles explicitly. No third-party implementation copied. Links in World-Radios.md.

## 2026-12-17: Placed radio registration and vehicle headset actions (0.1.0.230)

Investigated TFAR's read-only extracted static-radio snapshot (config version 1.-1.0.341): static_radios/XEH_postInit.sqf, instanciatedRadio.sqf and core/functions/plugin/fnc_sendSpeakerRadios.sqf initialize physical container settings and advertise their speaker. No reference source or assets copied; no asserted upstream revision. The user's saved test mission contains the correct LR station with fallback PRI 30 / ADD 30.1, rather than a decorative prop.

A new production worldTick regression exposed scientific notation in native commands: physical peer 6000000 serialized as 6e+06, incompatible with the native integer parser. Registration, scan, binding and revocation now serialize full decimal IDs. Earlier native-only routing tests bypassed this SQF command construction and did not catch it. Native code remains unchanged from build 229.

Placed stations now register explicitly through their object init, retain periodic discovery as recovery, and use damage rather than alive for prop eligibility. A direct config ACE action offers Pick up radio handset on the station without requiring published discovery metadata. Removed the redundant dynamic station action; ground holders retain dynamic menus. Server pickup can recover a missing nearby station registration with existing ownership, class, range and single-user checks. New worldRegister function belongs to radios; no new folders/dependencies. Diagnostics remain behind default-off RPT debug.

Moved intercom actions from player ACE self-actions onto the occupied vehicle's ACE interactions. Connected headsets offer Disconnect headset; disconnected headsets offer Connect headset. Volume actions and non-ACE scroll equivalents remain. Other vehicle and ordinary car eligibility are rejected; automatic reconnect and networking remain unchanged.

Validation: 51 production SQF world-radio checks passed, including explicit station initialization, undamaged prop registration with alive=false, LR 30/30.1 bridge command construction, stable IDs, scanning, handset binding and destruction cleanup. 20 intercom checks passed including vehicle registration and conditional labels. Engine APIs are shimmed, not runtime proof. Warning-free HEMTT build passed (400 SQF, 11 PBOs). Arma game was closed before local rebuild; only launcher was running. Pending: actual ACE interaction placement, own carried LR to independent placed LR speaker, dedicated/JIP, vehicle seat interaction and server/client audio. Workshop untouched; nothing committed, pushed or published.

## 2026-12-17: Physical speaker origin and reflection removal (0.1.0.229)

User reported a carried LR transmission not audible from a separate placed LR at 30 MHz, and requested removal of all echo systems. Native authenticated tests reproduce this topology in Realism and confirm separate-station speaker delivery to the original talker, for LR at 30 MHz and SR. This is not blocked by transmitter duplicate suppression. Actual reported in-game silence remains unconfirmed pending retest.

Corrected the acoustic integration: world-radio entries now publish their physical peer ID, allowing nearby client geometry queries to identify and ignore the emitting object. Previously only player and built-in vehicle speaker IDs resolved; a placed set could obstruct itself. Non-person world radios now emit above the object's ground origin, using model bounds. Transition diagnostics use the existing default-off RPT option. Existing handset entry consumers tolerate the added metadata.

Removed remaining music echo/reverb DSP, its profile storage/native command, scheduled room-probing timer, three obsolete SQF functions and registrations, and environment_audio.hpp. Removed reflection-only tests while retaining shared Zeus route tests. Voice reflection playback was already absent. Indoor muffling, obstruction, street-routing/filter code, radio processing and actual independent loudspeaker reproduction remain. No new folders, dependencies or reference transfers.

Validation: 38 production SQF profile/authority/ACE/emitter-resolution checks passed. Native suite and compilation passed, including carried-to-separate-station return playback with requested Realism propagation, LR 30 MHz, and existing radio/music-path primitives, handset and Zeus checks. Warning-free HEMTT build passed (399 SQF, 11 PBOs); packaged DLL hash verified. Arma was confirmed closed before local rebuilding. In-game sound, table/ground placements, dedicated/JIP and performance remain pending. Workshop untouched; nothing committed, pushed or published.

## 2026-12-17: Scheduled RF work and prop handset actions (0.1.0.228)

The user's build-227 RPT confirmed idle tower-path calculations and a 21-second ACE terrain initialization, without a Fieldlink script error in the inspected session. This does not establish a single cause for reported stutters. Moved RF propagation from an unscheduled CBA batch to one scheduled worker, with a yield between paths and scriptDone-based overlap/error recovery. Geometry, reception policies, music and proximity acoustics remain unchanged. Frame-time improvement needs in-game measurement.

Placed radios and ground radio holders now register their ACE handset action at the top level. They previously required ACE_MainActions, which is not defined by the station props. Person interactions retain ACE_MainActions; hangup retains ACE_SelfActions. Full handset functionality was already implemented, but actual ACE placement and multiplayer use remain pending acceptance.

Validation: 35 production world-radio/profile/authority/ACE-registration checks and 22 terrain/spectrum/environment checks passed; HEMTT check passed (402 SQF). Warning-free HEMTT build passed (11 PBOs); packaged native DLL hash verified. Native code unchanged from validated build 227. User closed Arma before rebuilding. Workshop untouched; nothing committed, pushed or published.

## 2026-12-17: Configurable RF surroundings and frequency propagation (0.1.0.227)

Added server-side antenna surroundings estimates for carried-radio vehicle shielding, roof-and-wall enclosure and local foliage above antenna height. External vehicle/tower objects do not receive carried-cabin penalties. Per-object caches invalidate on movement, vehicle changes and turning out; geometry work remains bounded. Radios addon owns new antennaEnvironment and pure pathSpectrum helpers; no new folders or dependencies.

Terrain sampling now records the dominant knife-edge parameter, including obstruction position. Original bounded diffraction/cover calibration produces 30/512 MHz loss endpoints; the native relay interpolates for the actual transmitting frequency and smooths both endpoints by elapsed time. Geometry is shared safely across PRI/ADD, SR/LR and scanning, with frequency-specific tower routing preserved. This remains a gameplay approximation, not a full RF power budget or material simulation.

Existing mode values are preserved: Realism (1, default) and Arcade distance-only (0). New server/mission sliders control frequency effects (0-1) and surroundings (0-2), default 1, with separate tower controls. Tower occlusion off bypasses all tower environmental penalties. Direct Arcade bypasses the new direct losses. Setting changes clear native path caches. Existing nominal equipment ranges, jamming, music, proximity, phone and intercom behavior are preserved. Throttled RPT diagnostics require the existing default-off debug option. Server SQF/native bridge supplies two calibration losses; update them together. Player packet format is unchanged.

TRE was read-only design reference, with no code/assets transferred; the previously documented extracted snapshot has no asserted upstream revision. Standard single-edge math and Arma raycast documentation are linked in [Radio propagation](../Systems/Radio-Propagation.md), which includes settings and runtime acceptance checks.

Validation: 11 production terrain/spectrum checks and 11 antenna/cache checks with explicit engine shims passed. Native suite passed, including frequency interpolation, same-time slot smoothing, authenticated retuning and Arcade bypass, plus existing audio/routing regressions. Native DLL compiled and staged. Warning-free HEMTT build passed (402 SQF files, 11 PBOs); packaged native DLL SHA256 matches the staged DLL. Actual Arma geometry, multiplayer/JIP, gameplay balance and server performance still require testing. Workshop untouched; nothing committed, pushed or published.

## 2026-12-16: Speech-driven mouth movement (0.1.0.226)

Added a native microphone-activity query, separate from proximity/AI speech status, covering active proximity/intercom, radio and phone paths. It is evaluated before game-background mixing and ignores silent PTT, mute, diagnostics and received audio. Voice addon owns owner-validated speaking reports and local setRandomLip application on each client, with immediate own-player updates, one-second stale-report expiry and death/ownership/departure/mission cleanup. Uses Arma randomized lip animation, not phoneme synchronization. RPT diagnostics remain default-off.

Recorded the agreed smartphone, broadcast station and three-model field telephone network in Future-Features.md as deferred design work, including camera switching, private earbuds, GPS/BFT permissions and unresolved video feasibility. No implementation of those systems. Commercial hosting removed from requested scope, Signal Scraper deferred and TeamSpeak remains distant backlog.

Validation: native test suite passed with new mouth gating cases; 11 production SQF authority/lifecycle checks passed. Native DLL compiled and staged. HEMTT source checks passed. Warning-free HEMTT build passed (400 SQF, 11 PBOs); local 226 archive verified all 17 files and packaged DLL matches staged DLL. In-game/dedicated validation remains pending. See [Mouth movement](../Systems/Mouth-Movement.md). Workshop untouched; no commit, push or publication.

## 2026-12-16: Crew and passenger intercom networks (0.1.0.225)

Implemented automatic seat-based crew/passenger networks on existing armored/aircraft intercom vehicles. Normal speech remains voice-activated with no ordinary intercom PTT. Rebindable combined-network PTT defaults to Ctrl+Shift+Space, reaching both networks without duplicate delivery. Added personal intercom gain (CBA client setting, default 100%), headset toggle and volume controls through ACE self-actions, non-ACE scroll actions and optional keybinds. Physical proximity speech remains available when disconnected. Infantry phone joins Crew. Zeus selected-person listening follows the selected network and selected-vehicle monitoring hears both networks.

Voice addon owns new profile/request/client/input functions and native state/routing/mixer changes. It consumes the existing radio input-matching and Arsenal-detection interfaces. Server verifies request owner, derives vehicle/seat, applies communication policy and expires all-call after 0.75 seconds. Vehicle/respawn changes reconnect automatically. Key release, UI closure and focus loss clear all-call. Queued intercom frames are checked against current headset/network state. RPT transitions remain behind default-off debug. No new directories or reference assets. CBA settings and ACE action signatures were checked against upstream source, with no implementation copied. See [Vehicle intercom](../Systems/Vehicle-Intercom.md).

Validation: 15 production SQF seat/authority/expiry/input checks and 23 existing radio PTT checks passed. Native suite passed, including crew/passenger isolation, all-call, disconnect, phone and Zeus policy, gain, queued packet checks and authenticated UDP separation/single delivery. HEMTT check passed (398 SQF, 17 configs); native compilation passed. Warning-free HEMTT build passed (11 PBOs); local 225 archive verified all 17 files and packaged DLL matches staged DLL. In-game and dedicated multiplayer acceptance remain pending, with a three-player checklist in the system document. Client and server must both update. Workshop untouched; no commit, push or publication.

## 2026-12-16: Channel-only programmer (0.1.0.224)

Removed the programmer Frequencies tab and its independent SET PRI/ADD controls. Channels is now the initial page, alongside Audio. Removed Edit / Add Personal Channels and its unused personal-editor branch from the shared Eden editor. Channel Swap, Monitor, scanning, audio controls, existing slots/saved tuning and manual radio keypad tuning remain. Eden Radio Net Plan and Zeus mission programming remain available. The prior compact transmit panel changes are included.

Validation: 17 production channel tests and HEMTT check passed. HEMTT build passed (394 SQF, 11 PBOs); the local 224 archive verified all 17 files. In-game layout verification remains pending. Workshop untouched; no commit, push or publication.

## 2026-12-16: Compact transmit panel (0.1.0.223, packaging pending)

The gameplay transmit panel now shows SR/LR, PRI/ADD selection, channel number and both programmed frequencies in MHz. Reduced normal gameplay width from 19% to 14% of the safe zone and moved the panel to a 0.2% bottom/right inset. Borrowed handsets retain extra width for their status. Increased height for three readable lines. The user confirmed the prior handset callback error is gone.

Validation: HEMTT check passed (394 SQF, 17 configs). HEMTT build could not remove the locked local build directory, reporting Windows sharing/access errors. No 223 package was produced; the local test folder may be incomplete following attempted build cleanup. Rebuild after the lock clears before launching that copy. Runtime layout remains pending. Workshop untouched; nothing committed, pushed or published.

Radio redesign remains discussion only: preset-only and direct-tuning item modes could share existing frequency routing and scanning. No channel-mode restrictions were implemented in this change.

## 2026-12-16: Handset timer and music apostrophe fixes (0.1.0.222)

Fixed the handset interaction timer receiving CBA's [arguments, handle] tuple as a string action mode. The timer now calls with explicit empty arguments, and the action entry point normalizes callback arguments while preserving ACE child-action calls. Replaced corrupted apostrophe literals in the music screen's static and dynamic player mute labels with an HTML entity and JavaScript escape.

Validation: 31 production SQF profile/import/authority and callback-argument checks passed. Music JavaScript syntax and actual mute/unmute label expressions passed. Warning-free HEMTT build passed (394 SQF, 11 PBOs); local 222 ZIP verified all 17 files. In-game handset interaction and music-screen rendering still require confirmation. The user confirmed the prior fixed-radio headings and Radio Net Plan listing work; shared-handset multiplayer testing remains pending. No Workshop changes, commit, push or publication.

## 2026-12-16: Fixed-radio headings and Radio Net Plan import (0.1.0.221)

Replaced the space-padded heading string with individual column headings using the same offsets as the inputs and checkboxes. Opening the fixed-radio Eden editor now reads saved Radio Net Plan module attributes and appends validated same-band entries, suppressing exact duplicates while retaining existing local rows and selections. Single-frequency presets use the same PRI/ADD; paired channels preserve both. Imported protection codes survive editor save and runtime default/scan selection. Existing three-field unencrypted station rows remain supported. No native audio changes.

Validation: 28 production SQF profile/import/authority checks passed, including band filtering, invalid rows, duplicate suppression, paired/single presets, leading-zero codes, default protection and monitored PRI codes. Warning-free HEMTT build passed (394 SQF, 11 PBOs); verified all 17 files in the local 221 ZIP. Inspected packed config for converter registration and preservation of the House_F correction. Native Eden layout, module discovery and attribute roundtrip require in-game confirmation. Local build only; Workshop untouched, no commit, push or publication.

## 2026-12-16: Remove incomplete Static declaration (0.1.0.220)

The user reported a startup error, No entry CfgVehicles/Static.scope, after 219. That patch still defined an incomplete Static class body. Removed the Static declaration entirely. Placed radios now use a forward declaration of House_F, matching the existing speakers/beacons, with house simulation and Small_items vehicle class. Radio editor attributes are defined on the Fieldlink subclass without declaring engine-base attributes. Added the actual A3_Structures_F dependency.

Warning-free HEMTT build passed (393 SQF, 11 PBOs). Extracted and derapified the packaged radio config: no Static declaration, House_F is forward-declared, station inheritance and editor attributes are present. Verified all 17 files in the local 220 ZIP. Arma startup, Props listing and station attributes still require runtime confirmation. This supersedes the unsuccessful 219 correction. Workshop untouched; no commit, push or publication.

## 2026-12-16: Restore Eden Props inheritance (0.1.0.219)

Corrected the placed-radio config introduced in 218: it redeclared Arma's shared Static class with LandVehicle as its parent. This changed an engine-wide inheritance relationship and could remove existing Fieldlink equipment from Eden's Props listing. The external declaration now preserves the engine parent; only Fieldlink's radio station subclass is extended. Reused the shared editor category macro. No equipment class names, mission settings or native audio changes.

Validation: source review confirms the global parent override is removed. Warning-free HEMTT build passed: 393 SQF files and 11 PBOs. Local 219 ZIP verified all 17 packaged files. Arma restart and verification of Props > Fieldlink > Communications Equipment remain required. Workshop untouched; no commit, push or publication.

## 2026-12-16: Physical radios and shared handsets (0.1.0.218)

Added Eden 152 and LR-20 handset stations using the existing inventory models and materials. Their Fixed radio programming attribute opens a ten-row, expandable channel editor with PRI/ADD frequencies, default-channel selection and Monitor checkboxes. Speakers start on; mission programming stays locked for handset users. Empty plans use band defaults; invalid plans fall back with default-off debug diagnostics.

Server discovery preserves numbered tuning, encryption, volume and speaker state across carriers, corpses and ground holders. Independent native receivers continue speaker playback without a living carrier. ACE and non-ACE handset actions support placed/dropped radios and another soldier's carried LR. One external user can attach within three metres and remain within five. Handset reception/PTT takes priority over equipped radios, shows fixed tuning in the HUD, and restores ordinary controls after hangup, distance, incapacitation, death, transfer or deletion. Both carrier and handset listen; native per-radio arbitration permits one transmitter and uses the physical set's position. Vehicle cabin behavior and existing range profiles are preserved.

Implementation remains in radios, concrete SR/LR classes and voice/native. No model rebake, new addon, external dependency, handset animation or cable. The original model source/texture pairing was retained. [Setup and runtime checklist](../Systems/World-Radios.md).

Validation: 21 production profile/authority checks with engine/network shims; 23 PTT, 17 channel, 38 equipment/range and 13 Arsenal/Eden checks passed. Encrypted native UDP tests cover both bands, carrier-death reception, PRI/ADD and scan priority, duplicate speaker suppression, transmission arbitration/origin, distance and deletion; existing native audio/routing tests passed. Warning-free native and HEMTT builds, 393 SQF and 11 PBOs. Verified all 17 files in the local Fieldlink-0.1.0.218.zip against the build folder. Inspected both SR/LR PBOs for version 218 and the matching P3D, RVMAT and three PAA assets.

Pending: actual Eden attribute save/reopen, model/table placement, ACE/scroll menus, carried/dead/dropped inventory transitions, multiplayer/JIP/reconnect and rebound controls in Arma. Local build only; Workshop untouched, no commit, push or publication.

## 2026-12-16: Loadable equipment example (example 0.1.0.1)

Added a repeatable Build.ps1 for the existing examples/ui_provider source. It stages explicit runtime files under its ignored .build directory, builds one independent PBO with HEMTT and produces dist/@Fieldlink_Equipment_Example plus a ZIP. Standardized the PBO prefix and function path together to ib\example_ui_provider\addons\main. Added mod metadata, local-load instructions and an in-game test checklist. The example includes the 2.1 km SR, 12 km LR, 512 numbered identities, booster/personal-beacon families, jammer and vehicle rescue beacon; no Halo dependency or new models.

Validation: warning-free standalone HEMTT build (one SQF, one PBO); inspected packed config for both ranges, all numbered classes and custom equipment; all four ZIP files match the loadable folder by SHA-256. The 38 equipment/range regression checks passed. Actual Arma, ACE, range and multiplayer testing remain pending. Core Fieldlink stays at 217. Neither the core test copy nor Workshop was changed; no commit, push or publication.

## 2026-12-16: Custom radio ranges and inherited equipment (0.1.0.217)

Documented and regression-tested per-item SR/LR nominal ranges, which were already read by the server. Invalid LR values now fall back to 20 km rather than SR defaults; invalid backpack override types are handled safely. Existing range bounds, coefficients, boosters, environmental propagation and vehicle behavior are unchanged. Radio allocation debug includes the configured range.

Booster detection now accepts inherited items, locks the preview to the selected item, deploys its configured antenna subclass and restores the exact item on collapse or full-inventory ground drop. Personal beacons support inherited object/texture configuration and validated custom side variants, discovered by ACE and non-ACE actions; binding and pickup preserve custom family and original side. Replaced the stock-only color/variant lookup. Vehicle rescue beacons preserve custom classes through vehicle return/grab and accept a vehicle config default. Beacon/jammer previews use custom model geometry; jammer previews are local simple objects and cannot register as live jammers. Optional terminal-animation disabling supports replacement jammer models.

Shared object-class validation stays in main; operational logic stays in radios, beacon and jamming. Expanded the existing source-only UI provider example with 2.1 km SR, 12 km LR and inherited equipment definitions. No new folders, native binaries, external dependencies or settings. [Authoring guide](../Systems/Custom-Equipment.md). New diagnostics follow default-off RPT debug.

Offline validation: 38 production range/inheritance/binding/booster lifecycle checks with explicit engine/network shims; radio family/allocation, Arsenal/Eden, device selection, SOS, propagation and logging regressions. Example config parsed separately. Warning-free HEMTT build compiled 388 SQF files and built 11 PBOs; Package-Build verified all 17 files in the local Fieldlink-0.1.0.217.zip. Runtime acceptance remains pending for custom geometry, ACE actions/loadouts, captured-side variants, full inventories, multiplayer/JIP and vehicle storage. The prior 216 UI opening test was user-confirmed working; native-only UI replacement testing remains separate. No Workshop changes, commit, push or publication.

## 2026-12-16: Native tablet and phone providers (0.1.0.216)

Fixed the core tablet opening error caused by keybind callbacks passing a Display where an optional item classname was expected. Tablet, phone and signal-tool openers now inspect the value type before using it, while preserving explicit custom-item selection.

Added opt-in native Tablet/Phone renderers under CfgFieldlinkUIProviders. Native content roots replace browser controls and receive typed live state, create and destroy messages. The shared uiEvent boundary preserves existing view/busy checks and server authority. Existing HTML providers retain their protocol through uiMessage. Missing callbacks or reported callback failures fall back to HTML; cleanup is scoped to each surface and page/display lifetime. All new diagnostics use the default-off RPT debug gate. No stock or Halo interface was automatically converted to native controls. The provider guide includes registration, message/event contracts and a native callback skeleton.

Validation: 51 native transport/opening/event tests, 34 provider policy checks plus watchdog coverage, 8407 tablet validation cases, 33 phone checks, 13 item selection checks, 12 logging checks, named-save/settings/theme regressions and phone/tablet Chromium checks. Updated two stale browser-test expectations for the existing function-key save payload and scrollable settings form; no HTML changes were required. Warning-free HEMTT build compiled 386 SQF files and built 11 PBOs. Local Fieldlink-0.1.0.216.zip verified all 17 files.

Pending Arma checks: reopen the Halo tablet using the keybind; test native provider control focus, navigation, map/header/footer geometry, live state/actions, page cleanup and fallback at different UI scales. Actual native display behavior and multiplayer validation are not established by offline tests. No Workshop changes, commit, push or publication.

## 2026-12-16: Halo equipment example addon (example 0.1.0.1)

Added a separate buildable addon under examples/halo_equipment, owning all its runtime code in its own addons/main. Nine public items: ODST wrist, Spartan helmet and Marine handheld SR/LR radios, UNSC TACPAD, COMSEC Programmer and Signal Recon Tool. Six radio families each supply 256 hidden identities. Item bindings select original native layouts/artwork; the tablet supplies a protocol-preserving document with a three-column home screen. Programmer keeps all frequency/channel/audio actions; LR layouts also expose validated CH +/- actions. Rendering reads Fieldlink state and removes its display callback on close. Diagnostics use Fieldlink's default-off RPT debug gate.

As requested, existing Fieldlink world models are inherited: wrist/helmet mounting here describes UI presentation, with no new wearable models. No Halo game assets, LS/reference code or TGF files were copied. Source geometry, SVG/PAA artwork, generation/build tools, setup guide, source hash and runtime checklist are included. Main Fieldlink version remains 0.1.0.215. The standalone package is unsigned and requires Fieldlink on server and clients.

Validation: 4,617 production family/identity/capability checks, all radio control bounds/overlap checks, unchanged tablet bridge plus home-grid/map/feed checks at three resolutions, and standalone HEMTT build (four SQF files, one PBO). Browser design previews visually reviewed, not Arma screenshots. Native click regions, live radio actions, signal-tool pin/resize, loadout persistence and dedicated/JIP validation remain pending. [Example guide](../../examples/halo_equipment/README.md). Local test package prepared under examples/halo_equipment/dist. No Workshop changes, commit, push or publication.

## 2026-12-16: Item-selected device interfaces (0.1.0.215)

Phone, tablet and signal-tool subclasses now inherit shared client/server device capabilities and select fieldlink_uiProvider automatically. Named open calls can target a carried class; otherwise bound custom items take priority, sorted deterministically. Removing the bound phone/tablet/tool closes its screen. Custom tablets remain eligible for slot login, tracking and support; phones and signal tools retain existing communication, detection and hacking rules.

Added SignalTool and Jammer native layout hooks, including the signal-tool pinned HUD and rebuilt app views. An optional hidden programmer item base lets external items override the programmer interface; without one, the integrated programmer follows the radio. Speaker/vehicle and jammer object providers are supported. Inventory-deployed speakers preserve their original item provider and return that item when packed. Browser watchdogs resolve the effective provider; native tablet recovery bypasses a bound provider for the current session.

Shared capability resolution lives in addons/main, device hooks and authority checks remain in their owning addons. Expanded the source-only example with phone, tablet, signal-tool and programmer items. No reference assets copied or TGF files edited. See [provider contract](../Systems/UI-Providers.md).

Validation: 13 production device selection/access cases, 29 provider policy cases plus item-bound browser watchdog checks, 32 Squad Manager checks plus browser tests, 8407 tablet checks, phone/speaker/theme regressions and default-off RPT logging audit. Native custom layouts, mixed inventories, pinned tool behavior, speaker pack/deploy identity and dedicated/JIP access still require in-game validation. Warning-free HEMTT build compiled 383 SQF files and built 11 PBOs; local Fieldlink-0.1.0.215.zip verified all 17 packaged files. No Workshop changes, commit, push or publication.

## 2026-12-16: Item-selected radio interfaces (0.1.0.214)

Custom SR/LR items now choose their registered UI provider through inherited fieldlink_uiProvider, ahead of the optional global picker. The programmer follows the same item. Switching carried radio identities rebuilds the panel. Added equipment-family resolution separate from the canonical SR/LR transport band, custom prototype allocation into existing numbered classes, and family-preserving loadout normalization. Prototype filtering is shared across allocation, selection, PTT inventory, save and restore paths. Invalid families/identities are rejected.

The standalone UI provider example now defines distinct SR and LR items with 256 numbered subclasses each. No actual TGF assets or classes were edited. Item-specific phone/tablet families and LR backpack identity customization remain outside this radio change. [Setup contract](../Systems/UI-Providers.md).

Reference study: extracted LS radios CfgWeapons.hpp uses tf_dialog/tf_parent and ace_arsenal_uniqueBase; compat_tfar/ui/cloneComlink.hpp supplies a separate layout bound to TFAR actions. Read-only architecture study, no source/artwork copied and no TFAR dependency. No standalone reference Git revision available; CfgWeapons.hpp SHA256 310314C7F88193CE527DD17A08B4195A34196D7ACBE242BCD5DF84D9D4A6195E.

Validation: 19 production family/allocation/loadout checks, 21 provider checks plus browser watchdog, Arsenal/Eden regressions, radio channels, PTT and Squad Manager checks; warning-free HEMTT build with 382 SQF files and 11 PBOs. Allocation diagnostics remain behind default-off RPT debug. Actual custom-item allocation, carrying stock/custom radios together, switching panels and dedicated/ACE persistence still need in-game testing. No Workshop changes, commit, push or publication.

## 2026-12-16: Replaceable device layouts (0.1.0.213)

Added CfgFieldlinkUIProviders v1 and local Device layouts selection, independent of appearance themes. Optional native layout/cleanup callbacks cover SR, LR, Phone, Tablet, Music and Programmer. Tablet/phone/music can load custom HTML through existing validated device bridges; missing documents and failed ready handshakes restore stock content. A native tablet reset button restores Fieldlink layouts. Core control/state/permission ownership is preserved; provider scripts are trusted addon code, not sandboxed or transactionally rolled back.

Added examples/ui_provider with a standalone alternate wide radio/phone console and programmer placement. Folder is source-only and excluded from builds. Shared dispatch/watchdog live in addons/main; hooks remain in each device addon. No TGF/reference source changed. [Provider guide](../Systems/UI-Providers.md) records the native/browser contracts and limitations.

Validation: 17 production provider policy cases, browser watchdog tests, existing appearance/browser checks and example config/SQF syntax validation; warning-free HEMTT build with 380 SQF files and 11 PBOs. Native Arma layout, device focus/actions, custom browser documents, cleanup and multi-resolution behavior remain pending. No Workshop changes, commit, push or publication.

## 2026-12-16: External UI themes (0.1.0.212)

Added versioned CfgFieldlinkThemes registration, a local tablet Settings appearance picker, and data-only hooks for tablet/SR/LR/programmer artwork, colors and fonts. Built-in appearance remains the default; explicit themes override the personal tablet appearance until switched back. Missing/invalid fields fall back independently. Existing controls, geometry, map transparency and radio behavior remain owned by Fieldlink.

Added standalone example source in examples/ui_theme (excluded from Fieldlink packages), plus [API/setup documentation](../Systems/External-UI-Themes.md). Shared resolver ownership is addons/main; tablet and radio presentation layers consume it. No native audio changes or new dependencies. Squad Manager's basic assignment flow was user-confirmed before this task; dedicated/JIP validation remains separate.

Validation: 17 production resolver cases with file availability mocked, browser selection/rendering and built-in/personal restoration, 8407 tablet cases, 17 radio channel checks, 12 RPT checks; example config parsed by HEMTT; warning-free build with 378 SQF files and 11 PBOs. Native Arma artwork/font behavior and multi-resolution testing remain pending. No Workshop edits, commit, push or publication.

## 2026-12-16: Squad Manager slot provisioning (0.1.0.211)

Added Eden Squad Manager with per-slot branch/role, fireteam and duty configuration, optional OrBat link, and squad-scoped radio frequency/channel presets. Server-owned assignments automatically log in tablet holders and take precedence over saved/manual roles. Existing role limits still apply. Lifecycle handling covers delayed acquisition, respawn, reconnect and revocation when leaving a slot. Radio presets use existing programmer interfaces without automatic retuning or personal-save writes. RPT diagnostics remain gated off by default.

Validation: 31 Squad Manager SQF checks and editor browser checks; existing OrBat, radio, tablet and logging regression suites; warning-free HEMTT build with 377 SQF files and 11 PBOs. Dedicated/JIP and actual Eden slot behavior require runtime testing. See [Squad Manager](../Systems/Squad-Manager.md). Development package only; no Workshop changes, commit, push or publication.

## 0.1.0.210: Eden OrBat Manager (2026-12-16)

Added one Eden OrBat Manager module per company with an embedded roster editor. Authors select a side, define platoon names/types/branches, optional HQ groups and named squads/crews/flights using existing Eden groups. Selected unnamed groups receive persistent variable names; existing names are preserved. No new folder, addon, DLL behavior or dependency. No reference source changed.

Server initialization validates the schema, side and duplicate group assignments, gives formations stable mission IDs, and runs once. Runtime BFC/platoon edits take precedence over defaults and survive repeat initialization/JIP. Same-side users can browse company/platoon/squad members, including AI and headquarters. Missing groups retain empty entries; live membership and command ownership resolve from current groups and authenticated sessions. Configured formations feed marker sharing and command recipients without duplicating session formations. Squad Manager auto-login, role slots and radio setup remain pending.

Validation: 38 production SQF policy/integration checks with engine/network shims; Chromium editor and tablet drill-down/authority checks; 12 default-off RPT checks and source audit. HEMTT build passed without warnings: 369 SQF files and 11 PBOs. Native binaries unchanged. Eden group-name persistence, preview, dedicated/JIP, disabled-AI slots and actual leader replacement still require runtime testing. See [OrBat Manager](../Systems/OrBat-Manager.md) for setup and the acceptance checklist. All new RPT output uses the shared default-off debug gate.

Build output is `.hemttout/build` (the existing local development test mod). No Steam Workshop copy was altered. No commit, push or publication.

## 0.1.0.209: Portable full-map Op Board Planner (2026-12-16)

Follow-up: user reported the local test copy looked good in solo testing. Multiplayer acceptance remains pending.

Added Op Board Planner in Eden and Zeus, plus the BFC tablet Full-map planner / Load file entry. Reuses native-map markers, drawings, polygon phases and clipped previews. Eden module attributes retain private working drafts. No mission-start publication. Added explicit selected-marker import, including configured icon classes and rectangle/ellipse outlines; originals are unchanged. Imported custom symbols require their marker addon on all participants.

Portable unencrypted `.flop` files live beside the DLL in `Op Boards`, independently of encrypted settings. Save Draft, Save As/Export, Refresh and file metadata support sharing while Arma is running. Wrong-terrain/invalid files are blocked. File writes are bounded, path-checked, atomic and retain replacement backups. Runtime files are excluded from source/package inputs.

Server-validated load/publication supports separate operations by default, explicit replacement, chosen receiving side, private editing until Publish Changes, stable active-phase identity and required replacement when deleting that phase. Revision conflicts preserve work and offer separate publication. Ordered chunk transfers and repeated-token handling protect incomplete/retried requests. BFC session/network ownership and Zeus assignment are enforced on the server. Existing side-filtered snapshots/JIP remain the reader path.

Validation: 19 production policy/geometry/imported-marker checks, 13 production server authorization/revision/chunk/idempotency/side-isolation checks (engine/network/parser shims), Chromium UI payload/rendering/overwrite/unsaved/terrain/width checks, portable native file tests, full native audio tests and 12 default-off RPT checks. HEMTT build passed without warnings: 364 SQF files and 11 PBOs. Package-Build verified all 17 files in `.hemttout/Fieldlink-0.1.0.209.zip`; the packaged DLL matches the newly built native DLL. Arma Eden/Zeus focus, gestures, cross-PC files, dedicated/JIP and concurrent publication remain unverified. Runtime acceptance and file format are documented in [Op Board Planner](../Systems/Op-Board-Planner.md).

All new diagnostics respect Enable RPT Debug, off by default. Native sources stay in existing main/voice ownership; planner code stays in tablet. No reference source changed. No installed Workshop/test-copy change, commit, push or publication.

## 0.1.0.208: Opt-in RPT debug logging (2026-12-15)

Added Configure Addons > Fieldlink Debug > Logging > Enable RPT Debug, default false, applied live. Setting fieldlink_main_rptDebug is local per machine with normal CBA server/mission override support (global mode 0). Enable on the dedicated server for server output and on a client for client output. Main owns preInit registration and rptLog, with explicit cba_settings/cba_xeh dependencies.

All 18 existing Fieldlink SQF RPT log sites now call the shared gate. Message-producing code is evaluated only when enabled; early messages before setting initialization are discarded, not buffered. Radio bridge diagnostic collection is also skipped while off, and enabling refreshes radio/beacon diagnostic caches. Covers relay startup/failures, radio bridge state, presets, beacon scans, jammer/tower placement and validation, infantry phone failures and Intel Library import diagnostics. Engine-generated script/extension errors, CBA's own logs, other mods and player-facing notices are not suppressed. Native runtime code has no direct RPT writer; the separate audio helper's console output and standalone test output are not RPT logging and are unchanged.

Validation: 12 production SQF-VM checks cover undefined/default-off state, lazy message evaluation, enabled logging, caller-scope formatting, immediate disable/re-enable, cache refresh and dedicated-server context. Source audit permits diag_log only in the shared gated writer. Reviewed CBA's callback convention and local/override semantics against its addSetting and XEH_preInit source. HEMTT build passed without warnings: 353 SQF files, 11 PBOs. Native binaries unchanged. Pending runtime checks: option visibility in Eden/client/server settings, fresh profile starts off, client/server separation, live toggling while transmitting/scanning and startup diagnostics with a persisted enabled setting. No installed-copy change, commit, push or publication.

## 0.1.0.207: Eden loadouts, preset heartbeat and tablet settings (2026-12-15)

Fixed the UI heartbeat passing its CBA per-frame arguments into pttUi as the mode. It now calls ["hook"] explicitly, allowing presetWatch to run and install the Zeus placement handler. This addresses the recurring Type Array error in fnc_pttUi and the resulting blocked preset editor. No change to preset authority, frequency validation or mission plan format.

Loadout normalization now runs for Eden/preview units, not only player. A dedicated idempotent compat_ace loadoutHooks function registers on Eden mission-new/load and mission postInit, with a real cba_loadout dependency. Player-only radio snapshot/restore remains restricted to the live player. Added ACE arsenal uniqueBase metadata for both radio families and personal beacon colors, inherited by hidden variants. Bound personal beacons normalize to visible base items in saved kit arrays. Live inventory/loot side binding is unchanged. Kits already overwritten without an item require adding that item again before resaving; unavailable items in restricted arsenals remain unavailable.

Replaced map-drawn YOU/CURSOR text/background with noninteractive native screen-space controls created after both maps. Font height is fixed in pixels, with a 360-pixel maximum-width bottom-right panel, independent of map zoom. Removed the previous projected-triangle/drawIcon readout. Focus/layering and readability at real interface scales still require Arma validation.

Both tablet save buttons now carry all six visible function-key choices in the same event as the save, validate them through the production profile schema, and capture them before writing. This removes reliance on earlier deferred dropdown events. Previously saved unavailable apps remain visible in the selector instead of becoming an empty selection. The exact reported in-game loss was not independently reproduced; browser and serialized SQF roundtrip tests pass. Added explanatory tooltip to optional Edit/Add Personal Channels, which remains for private PRI/ADD plans and extra slots.

Validation: 23 PTT checks including actual PFH argument shape and preset watcher continuation; 13 radio/beacon Arsenal checks including nonplayer Eden saves, live snapshots and restore isolation; 17 channel checks; 16 named-save/migration checks; browser tests of both save payloads, six dropdown changes and unavailable-app preservation; production profile validation and serialized named save/load with engine/storage I/O mocked. HEMTT build compiles 351 SQF files and 11 PBOs without warnings. Package-Build verified all 17 entries in .hemttout/Fieldlink-0.1.0.207.zip. Native audio/storage binaries unchanged.

Pending runtime checks: open Configure Radio Presets in Zeus, edit/reopen Radio Net Plan in Eden, save/reload numbered SR/LR plus both beacon colors in ACE from Eden and live play, save immediately after changing F1-F6 then restart/load, BFT minimum/maximum zoom and map click focus in both map types at 6/10-digit grids. The separate parseSimpleArray error is from SFX_ProjectR/bootstrap/XEH_preInit.sqf line 168 (SFX_FemaleFaces), confirmed in the supplied session RPT; no third-party code changed.

Source review: ACE save normalization explicitly reads ace_arsenal_uniqueBase for inventory and assigned items: https://raw.githubusercontent.com/acemod/ACE3/master/addons/arsenal/functions/fnc_replaceUniqueItemsLoadout.sqf . ACE save UI reads the Arsenal center through CBA getLoadout: https://raw.githubusercontent.com/acemod/ACE3/master/addons/arsenal/functions/fnc_buttonLoadoutsSave.sqf . References unchanged. No test-copy/Workshop installation, commit, push or publication.

## Build 206 Workshop publication (2026-12-15)

Explicitly authorized by the user. hemtt publish --yes completed with exit code 0 and confirmed update of existing Steam Workshop item 3854082067: https://steamcommunity.com/sharedfiles/filedetails/?id=3854082067 . Released version 0.1.0.206; metadata, visibility, dependencies and gallery preserved. Release archives: releases/fieldlink-0.1.0.206.zip and fieldlink-latest.zip. Build compiled 350 SQF files and 11 PBOs without warnings.

Custom changelog preflight failed before upload because HEMTT's parse-changelog dependency rejects four-part versions. Omitted that setting and published using its standard Version 0.1.0.206 Change Note. Detailed notes remain in docs/Changelog/Workshop-Changes.md and Full-Change-History.md. No content upload occurred during the failed preflight attempts.

Runtime acceptance remains pending as listed in the build 206 entry. Clients and dedicated servers should update together and restart. No manual replacement of the installed Workshop folder was performed; Steam may synchronize its subscribed copy normally. No Git commit or push.

## 0.1.0.206: Independent encrypted saves and named tablet setups (2026-12-15)

Moved Fieldlink-owned profile writes to a shared file-backed namespace. Existing tablet preferences and squad/air/armor templates, personal radio plans/monitors/gains and saved radio settings, phone preferences/high score, music player mutes and theme preference now use the storage API. CBA-owned addon settings and server-authoritative mission records are unchanged. Legacy Fieldlink profile values are imported only when the new settings file is missing; originals remain untouched and migration becomes durable on the next successful save. This prevents new Fieldlink save growth in the Arma profile, but does not shrink an already-existing profile.

Runtime creates saves beside fieldlink_x64.dll. Windows DPAPI encrypts files for the current Windows account. Data is not portable to another account/computer without a future export feature. Writes flush a temporary file, atomically replace the destination and preserve the previous encrypted file as .bak. Name encoding prevents traversal; link targets are rejected for writes. Transfers are serialized, chunked and bounded to 1 MiB encoded data. A damaged/unreadable settings file disables writes for that session rather than overwriting it. Native errors are reported; saved data is parsed as arrays, never executed. Source ownership: addons/main/native/save_store.hpp and main/functions/storage*, hosted through the existing extension; tablet owns named-profile UI and schema/restore logic. Added Windows crypt32 linking, no extra executable or third-party source.

Tablet Settings now offers named Save and Load, with the same saved-setup selector on branch selection. Up to 128 names, 1-48 printable ASCII characters, are indexed in settings; each tablet setup has its own encrypted file. Overwriting retains the prior file as backup. Saves capture current role/preferences and squad draft plus existing tablet templates. Loading changes local saved templates then invokes existing restoreCheck/login authorization; restricted roles/apps remain server-controlled and roster application is separate. Saved permissions are not a grant of authority. Named profiles do not export server Op Boards or mission OrBat data; those planned module/import systems remain separate.

Validation: native suite passed; dedicated storage tests passed encrypted chunked roundtrip, process-style reopen, replacement/backup, path isolation, corrupt-file rejection and bounds. SQF-VM passed 16 named-save/migration cases, 17 channel cases, 22 UI-PTT cases and 7 Arsenal cases plus config assertions. Browser checks passed Settings/branch selectors and exact save/load bridge payloads; rendered layout reviewed. Warning-free HEMTT build compiled 350 SQF files into 11 PBOs; all 17 package entries verified in Fieldlink-0.1.0.206.zip and packaged DLL SHA-256 matches the staged native build.

Pending runtime acceptance: migration from a real profile, save/restart/load under the installed mod, read-only folder errors, named setup switching across two servers with different permissions, restored roster templates and real radio/phone/music persistence. No Workshop installation, commit, push or publication. Build and package commands only write project output; runtime save folders are excluded from builds and Git. Final read-only check found Workshop main PBO 0.1.0.191 on disk, with Arma closed; the last session RPT still records 201. This task did not perform that installed-file change.

## 0.1.0.205: Numbered radio loadouts and Arsenal editing (2026-12-15)

Added explicit baseWeapon mappings to all SR/LR numbered instance classes. ACE checks saved item availability before CBA_preLoadoutSet runs, so the existing normalization hook alone could not recover a numbered radio excluded from the Arsenal catalogue. Instances remain hidden; their generic base must still be available in restricted arsenals. Existing CBA normalization and radio settings snapshots remain in place. No saved loadout files or profile data rewritten.

Paused client identity allocation while ACE or vanilla Arsenal is open and ignored late allocation replies during editing, leaving the base item intact for retry after closing. This prevents the allocator replacing the item while the player selects or saves equipment. Shared arsenalActive detection also serves PTT blocking without changing build 204 behavior. Ownership: radios functions/config and centralized instance macros/version. No new dependency or folder; native binaries unchanged.

Validation: 7 production SQF Arsenal regression checks plus SR/LR config assertions passed (nested normalization, unrelated items, repeat normalization, both Arsenal detection paths, late replies, close/retry and removed radio). All 22 PTT checks still pass. Warning-free HEMTT build compiled 346 SQF files into 11 PBOs; archive verified all 17 files. Pending Arma checks: load an existing numbered-radio kit in ACE, replace/remove SR and LR while Arsenal is open, save/reload, close to obtain a working numbered identity, and vanilla Arsenal behavior. No test-copy installation, commit, push or publication.

Source review: ACE verifyLoadout and baseWeapon confirm availability filtering precedes loadout application and honors the config baseWeapon property. https://raw.githubusercontent.com/acemod/ACE3/master/addons/arsenal/functions/fnc_verifyLoadout.sqf and https://raw.githubusercontent.com/acemod/ACE3/master/addons/arsenal/functions/fnc_baseWeapon.sqf . Reference trees unchanged.

## 0.1.0.204: Radio PTT during UI and ACE actions (2026-12-15)

Removed the blanket dialog-based radio transmission reset. All four existing rebindable SR/LR PRI/ADD PTT actions now use a shared input handler. Ordinary dialogs, tablet, maps and ACE medical/repair progress screens are allowed. Vanilla Arsenal and ACE Arsenal block PTT; opening either clears held transmission. Death/incapacitation policy and radio ownership checks remain. Losing game focus clears held input.

Added idempotent display input forwarding for Fieldlink PTT only, using the current CBA keybind list including alternate keyboard/mouse bindings. Physical-key release works across screens and after modifier or binding changes. Closing the originating display releases its held actions. UI hooks are installed once per display by the existing UI heartbeat, without forwarding unrelated addon actions or changing ACE treatment/repair behavior. Native audio and game-background capture gating are unchanged. Existing model changes through build 203 are preserved.

Ownership: addons/radios/functions and registrations; shared constants/version remain in addons/main/script_macros.hpp. Original implementation, no new folder or dependency. Read-only study of the local ACRE display-passthrough helper and ACE integration, plus public CBA getKeybind/key-handler and ACE progressBar sources; no reference files changed or copied. CBA source: https://raw.githubusercontent.com/CBATeam/CBA_A3/master/addons/keybinding/fnc_getKeybind.sqf . ACE source: https://raw.githubusercontent.com/acemod/ACE3/master/addons/common/functions/fnc_progressBar.sqf . Engine focus reference: https://community.bistudio.com/wiki/isGameFocused .

Validation: 22 production SQF input checks passed with display/CBA/engine state mocked: four slots, changed modifiers/screens, live rebind, alternate mouse input, display cleanup, both arsenal paths, focus and communication policy. Warning-free HEMTT build compiled 345 SQF files into 11 PBOs. Package-Build verified all 17 files in Fieldlink-0.1.0.204.zip. Native binaries unchanged; no native test rerun needed for this SQF-only change. Pending runtime acceptance: ACE repair and packing progress, medical UI, tablet HTML/map focus, both arsenals, release while switching/closing screens, and alternate keybinds. No installed-test-copy replacement, commit, push or publication.

## 0.1.0.203: Radio UV layout correction (2026-12-15)

User rejected the fragmented atlas in build 202 and requested large recognizable sections like their beacon's Painter export. Replaced global automatic projection with component-aware casing panels, cylindrical wraps and grouped controls/hardware. Lettering and fine grip/knurl detail are baked onto surfaces. Added named AtlasGuide SVGs. New UVs require the updated FBX and matching PNGs together; previous painting files are archived as Before-UV-Rework-202.zip in the same model folder.

Updated existing short_range/data and long_range/data assets only, plus shared build version. No placement/audio/UI changes or beacon edits. High visual meshes are now 9208 (152) and 9720 (LR-20) triangles; four visual LODs and five utility LODs remain. Source ownership/workflow: [Radio models](../Systems/Radio-Models.md). Native binaries unchanged.

Checks passed: chart separation, UV raster overlap/degeneracy, FBX scale, protected geometry, nine-LOD export, PAA mip/colour checks and 2D/3D preview inspection. Warning-free HEMTT build passed: 341 SQF files and 11 PBOs. In-game lighting, inventory orientation and distance transitions still need acceptance. No installation, commit, push or release.

## 0.1.0.202: Fieldlink 152 and LR-20 model sources (2026-12-15)

Model-and-texture-only pass explicitly requested by the user; deployment and radio audio integration deferred. Added original assets under the existing short_range/data and long_range/data ownership and changed only their inventory model references. Current UI artwork informed the styling; no third-party model/texture copied. Existing gameplay, UI and native binaries unchanged.

Editable sources: E:\Arma\Ironburrow Mods\Models\Fieldlink Radios. Separate-part Blender masters, single-set painting Blender/FBX, four 4K PNGs and UV SVG per model; Export-Textures.ps1 regenerates three PAA maps per addon without touching geometry. No native SPP. See [Radio model sources](../Systems/Radio-Models.md) for workflow and limitations.

Checks passed: nine LODs per P3D, exact protected-face retention, FBX metre scale, zero degenerate UV triangles and no overlap at 1024 raster resolution, 4096-square PAA/11 mips, colour conversion errors below one byte on average, both studio previews, and texture-only export workflow. HEMTT build passed: 341 SQF files and 11 PBOs. Visual LOD triangle counts are 27257/21903/17317/13799 (152) and 29369/23231/17969/13937 (LR-20). Static screen labels and conservative far LODs are deliberate; simple collision/shadow envelopes need refinement with future placed-prop work. Pending Arma checks: lighting, inventory/ground-holder orientation, distance transitions and dense scenes. No installation, commit, push or release.

## Build 201 local test-copy installation (2026-12-15)

At the user's request after Arma closed, installed the verified Fieldlink-0.1.0.201.zip into the existing @Fieldlink Workshop junction target (3854082067). Backed up replaced files and old signatures to work/test-copy-before-201-20261215-060456.zip. All 17 installed files match the archive by SHA-256; main/radios/voice PBO metadata confirms 0.1.0.201. Removed 11 obsolete build 191 signatures for the replaced PBOs. This is the unsigned local test build, not a Workshop publication or dedicated-server deployment. In-game acceptance is still pending. No source change, version increment, commit or push.

## 0.1.0.201: Paired radio channels and priority scanning (2026-12-15)

Added Frequencies, Channels and Audio programmer pages. SR/LR each start with ten personal paired channels, editable and expandable to 128. Mission paired channels appear first, followed by personal slots. Swap loads the selected PRI/ADD frequencies and codes while preserving master volume, ears and speaker mode. Monitor only changes scan membership. Existing frequency SET controls remain. Eden Radio Net Plan and Zeus preset editing now accept optional ADD frequency/code fields, preserving existing single-frequency entries and audience/revision handling. Retune acknowledgement prevents a delayed old state from overwriting a newly selected personal slot.

Added a separate, authenticated receive-only scanner. It monitors only selected primary frequencies, allows one scanned frequency at a time and holds until 700 ms quiet. Any active SR PRI/ADD or LR PRI/ADD reception preempts it. All four active slots remain simultaneously receivable; scanner state never changes PTT tuning. Stale scan configuration and removed radio bands stop reception. Scan is off each session; monitor choices persist by channel identity rather than server record ID. The HUD identifies scanning/held frequency/active-channel priority and the selected transmit channel.

Added independent client PRI/ADD volume trims, ear cycling and optional priority listening (other active streams stay audible at 35%). Priority defaults off. Rebindable next/previous and direct 1-10 channel controls have SR Alt and LR Ctrl+Alt defaults. Rebindable quick volume/ear/priority/scan actions are initially unbound. Personal plans and trims currently use existing profile storage; encrypted file migration remains separate backlog work. No extra port or runtime dependency. Native ownership is addons/voice/native; SQF/UI ownership is addons/radios. No reference material copied.

Validation: 17 production SQF channel checks passed. Native tests passed, including authenticated UDP reception on all four active SR/LR slots, one scanned primary, preemption/resumption, code rejection and expiry; existing routing, jammer, tower and music regressions passed. Warning-free HEMTT build compiled 341 SQF files and 11 PBOs. Package-Build verified all 17 archive files in Fieldlink-0.1.0.201.zip; native/include/packaged DLL hashes match. Diff check passed. Programmer layout, editor save/reload, rebindable controls, JIP and multiplayer listening remain pending in Arma. No commit, push, publish or installed-test-copy replacement.

Documentation ignore rules now expose the required handoff/changelog files and relevant radio guides to Git; no files were staged. Details and runtime checklist: [Radio channels and scanning](../Systems/Radio-Channels.md).

## 0.1.0.200: Radio propagation, first Tier 1 pass (2026-12-15)

Changed direct-radio environmental fading from a per-packet step to elapsed-time exponential easing (350 ms time constant). Repeated evaluation at the same time no longer accelerates recovery/attenuation. First or stale path measurements initialize directly to the measured obstruction, avoiding a clear-signal burst. Existing server path expiry, authentication, Arcade mode, SR/LR ranges, jammer authority and tower regeneration policy remain unchanged.

Terrain sampling now uses 64 to 256 intervals, aiming for 40 m spacing where the work cap allows, instead of fixed 64 intervals on every path. Bidirectional building probes merge objects across both directions/segments to avoid double charging one structure and reduce face-direction asymmetry. Direct and tower paths share this sampler while retaining their separate strength settings. Woodland sampling and cache are unchanged. This remains an equivalent-distance approximation, not an RF diffraction/material/antenna simulation.

Read-only reference study: TRE sys_signal getSignalCore and getAntennaEnvironment establish per-antenna-pair calculation and endpoint environment handling. No third-party code/assets copied and no dependency added. Current work is original changes to existing Fieldlink radios pathLoss and native voice relay. See Radio-Propagation.md for provenance and remaining scope.

Validation: full native voice/routing and music suites passed, including new elapsed-time fade/duplicate-listener/initial-stale path checks and existing tower/jamming regressions. Five production terrain sampling checks passed. Warning-free HEMTT build compiled 336 SQF files and 11 PBOs. Package-Build verified 17 archive files, and native/include/build DLL hashes match. Diff check passed. Dedicated-server terrain reception and performance remain pending. This is the first bounded propagation pass, not completion of the entire Tier 1 roadmap. No commit, push, publish or test-copy replacement.

## Planning additions: persistence, mission authoring and addon interfaces (2026-12-15)

Recorded eight requested additions in [Persistence and authoring backlog](../Systems/Persistence-and-Authoring-Backlog.md): encrypted mod-local storage, named tablet setups, Eden/Zeus Op Board Planner and automatic publication on file load, Eden OrBat Manager, linked Squad Manager with slot login/frequencies, external UI themes, configurable SR/LR radio ranges, and equipment inheritance. Added dependencies, ownership boundaries and acceptance criteria. This is planning only; no runtime implementation, version change or release. Existing Tier 1 order is unchanged.

## 0.1.0.199: Open outdoor paths and voice echo removal (2026-12-15)

Removed environmental reflections from all voice rendering, including proximity and physical radio speech. Removed the self-capture echo queue, self-return DSP, voice reflection sends/buses and voice environment storage. Environmental profiles/DSP remain for music. Existing voice obstruction/muffling, radio processing and intercom remain intact.

Preserved the build 198 visibility-graph street routing, route gain, final-corner direction and range policy. Clear outdoor segments now use a clear acoustic result instead of inheriting stale direct-obstruction muffling. Visibility checks prefer VIEW geometry with GEOM fallback; two 0.35 m lateral segments can find clear apertures around small posts, only if an entire segment clears. Solid walls and terrain still block routes. This does not guarantee every mod's fence geometry is transparent.

Indoor classification retains roof and same-structure wall checks but rejects three consecutive open directions (including wraparound). This separates open-front porches from rooms with ordinary doorways. Indoor muffling/filter strength and smoothing remain unchanged. Wide open-front garages intentionally classify as outdoor. Geometry checks remain approximate and require the recorded route's in-game review.

Validation: full native voice/routing and music suites passed. Seven smoothing, four graph, six enclosure, eighteen obstruction and fourteen environmental checks passed (49 total). Source guard confirms removed voice reflection paths are absent. HEMTT build passed without warnings, compiling 336 SQF files and 11 PBOs. Package-Build verified 17 archive files; compiled/include/build DLL hashes match. Diff check passed. Recorded-route listening, model geometry and performance remain pending. No commit, push, publish or test-copy replacement.

## 0.1.0.198: Consistent routed music and indoor detection (2026-12-14)

Replaced the first-building corner gain approximation with a bounded visibility graph. Clear bidirectional geometry segments connect up to six structures' corners; the shortest discovered path supplies attenuation, filtering and final-corner arrival direction together. Total path length drives range loss; no valid path retains strong muffling instead of the old gentle outdoor wall cap. Search is capped at 140 edge checks (each uses two surface rays plus terrain) and 100 m excess path length. Existing 0.75-second/1-m cache and 0.9-second outdoor smoothing remain. This is a bounded approximation, not a complete acoustic simulation; complex multi-block routes can exceed the budget and remain muffled.

Indoor detection now checks both wall-face directions, extends wall reach using the roof structure's dimensions (maximum 60 m), and requires four matching roof-structure wall directions rather than six. This addresses open doorways and larger rooms. Indoor filter strength, attenuation, response time and vehicle leakage limits are unchanged. Outdoor origin hints are ignored indoors and in cabins. Awnings, open garages and damaged buildings still need runtime classification checks.

Own outdoor reflections now wait at least 220 ms (or the estimated delay plus 120 ms, capped at 1.15 seconds). Doubled the wet-only self-return level, retaining speech ducking and no dry sidetone. Other players' reflection delays, radio audio and indoor reflection timing are unchanged. Speech-jamming comfort remains a listening acceptance requirement.

Ownership: existing speaker outdoorPath/occlusion/acousticPath and native music renderer/client, voice enclosed and self-return DSP. No new folder, dependency, setting or port. Validation: native voice/routing and music suites passed, including corner arrival direction, full route distance cutoff, identical indoor samples, minimum self-return delay and retained speech suppression. Seven smoothing, four production graph, eighteen obstruction and fourteen environment checks passed. Warning-free HEMTT build compiled 336 SQF files and 11 PBOs. Package-Build verified all 17 archive files; native/include/build DLL hashes match. Diff check passed. In-game geometry, sound quality, self-feedback comfort and performance remain pending. No commit, push, publish or test-copy replacement.

## 0.1.0.197: Outdoor music paths and restored reflections (2026-12-14)

Added music-only bounded corner-path probing around the first blocking building/wall: four corners and adjacent-corner routes are checked against terrain and solid structures, with a maximum 60 m detour. Only clear alternate segments improve the existing obstruction result. Results cache for up to 0.75 seconds or 1 m movement and invalidate on source/vehicle/listening-context changes. Outdoor smoothing uses 0.9 seconds; the indoor 0.45-second response, enclosure classification and original filter/volume policy remain unchanged. This is diffraction-style gain approximation, not full acoustic ray tracing, multi-block street routing or reflected-direction rendering.

Outdoor music retains more volume through its nominal range and fades to zero over a bounded 25 percent extension. The server supplies only that extra band; nominal range remains in metadata. Indoor/cabin rendering uses the original attenuation and limit, and closed-vehicle exterior leakage retains its 50 m maximum at full volume. Zero volume, mute and authenticated grants remain enforced. Clients and server must be updated together for the outer band.

Raised room/outdoor reflection profiles and the self-tail base gain. Own reflections remain separately reduced while speaking (4 percent of the self-return level, versus 2.5 percent previously); no dry sidetone or queued sentence playback is added. Vehicle reflections remain off. Actual audibility and delayed auditory feedback comfort require listening acceptance.

Ownership: new outdoorPath in existing addons/speaker, existing music filter/client and relay integration, voice environment profile/self-return tuning, and tools/Test-OutdoorMusic.py. No new folder, dependency, port or player setting. Validation: native voice/routing and music suites passed, including indoor attenuation and cabin-muffling equivalence, bounded relay delivery and self-return suppression. Environmental, obstruction and outdoor smoothing checks passed (14, 18 and 7 checks). Warning-free HEMTT build compiled 336 SQF files and 11 PBOs. Package-Build verified 17 archive files in Fieldlink-0.1.0.197.zip. In-game corner geometry, recorded-route listening, self-echo comfort and multi-emitter performance remain pending. The installed test copy has not been replaced. No commit, push or publish.

## 0.1.0.196: Natural reflection tails and delayed self-voice mitigation (2026-12-14)

Investigated Bohemia's environment-specific sound-tail layering and time-based transitions; references are in Environmental-Acoustics.md. No engine samples or implementation copied. Nearby outdoor reflections now use diffuse tails, blending toward distinct distant echoes as travel delay grows. Removed the intelligible early indoor tap and negative outdoor cluster offsets.

Separated own reflected speech from world voices/music. Reduced its base gain, strongly attenuated its return while the microphone speech gate is active, and eased recovery after speech. Only the remaining tail is heard after stopping; stale self-capture frames over 40 ms are discarded and its queue is capped at two frames. Self-return clears on disabled hearing/microphone, stale/dry environment and mode change. Transmit PCM and other listeners' audio are unaffected. The existing shared playback queue still contributes latency, so this mitigates rather than eliminates delayed auditory feedback.

Ownership: existing addons/voice native environment_audio.hpp, fieldlink.cc and tests. Shared environmental DSP continues to serve addons/speaker. No new folder, dependency, setting or port. Validation: full native voice/routing tests and separate music suite passed. Added checks for self-return attenuation during speech, surviving finite tail, disabled silence and outdoor onset no earlier than the configured delay within one sample. Warning-free HEMTT build compiled 335 SQF files and 11 PBOs; Package-Build verified 17 archive files, and native/include/build DLL hashes match. Diff check passed. Fieldlink-0.1.0.196.zip is prepared separately; the running Workshop copy was not replaced. In-game continuous speech, own shout, warehouses, street/canyon, vehicle dryness and other-player/music isolation remain to test. No commit, push or publish.

## 0.1.0.195: Vehicle reflections, infantry cable and DNS endpoints (2026-12-14)

Changed vehicle listening profiles to dry, including open seats and Zeus-selected vehicles; native voice/music mixers clear tails on a dry profile. On-foot listeners retain environmental reflections. Physical vehicle detection avoids treating an outside infantry-phone user as sitting inside the virtual intercom vehicle.

Changed infantry-phone rope anchor selection from the full bounding-box corner to a ray-detected rear hull surface. Three lateral candidates are checked; missing geometry cancels pickup with endpoint cleanup. Cable length follows endpoint distance plus modest slack instead of using range plus vehicle diagonal. Existing server authority, ten-metre hull range and disconnect cleanup remain. Engine reference links and runtime caveats are in Phone-Audio.md.

Added hostname resolution to both voice and music using the Windows IPv4 UDP resolver, retaining literal IPv4 entries. The existing server address setting accepts a plain hostname with a DNS A record; ports remain separate and unchanged. URLs, embedded ports, backslashes and whitespace are rejected. Resolution occurs on client start/reconnect; an active connection does not follow DNS changes live. No IPv6/SRV support and no DNS/firewall/service changes made.

Ownership: existing addons/voice and addons/speaker code. No new folder, dependency, setting or port. Validation: full native voice/routing suite and separate music suite passed, with actual loopback relay connections using localhost in both clients, retained literal-IP coverage and malformed-address rejection. Fourteen profile and eighteen obstruction checks passed. Warning-free HEMTT build compiled 335 SQF files and 11 PBOs. Package-Build verified 17 files in Fieldlink-0.1.0.195.zip; native/include/build DLL hashes match. Diff checks passed. Vehicle dry behavior, actual hull attachment/rope physics, locality/JIP and public DNS over a dedicated server still require the build 195 runtime checklist. No runtime acceptance, commit, push or publish.

## 0.1.0.194: Softer, diffuse environmental reverb (2026-12-14)

Changed the rough repeating echo reported in build 193 to an original eight-line diffuse indoor reverb with short pre-delay and damped late reflections. Outdoor reflections are a softened finite cluster with one quieter distant return, without a feedback repeat loop. Reduced indoor/outdoor wet levels, room decay, music sends and local self-return. Fixed-delay tap crossfades and eased room blending reduce abrupt changes and pitch artifacts when environmental profiles change. Existing receive-only routing, obstruction and panning remain in place.

Ownership: addons/voice environment_audio.hpp, environmentProfile and local reflected-voice gain; shared DSP also serves music at 48 kHz. No new folders, dependencies, settings or ports. Design principles referenced in docs/Systems/Environmental-Acoustics.md; no third-party implementation copied. Removed the previous four-tap feedback implementation rather than retaining a fallback.

Validation: full native voice/routing tests passed, including new sustained-input room/outdoor transition and reset checks at both render rates. Independent MP3/music routing, panning, mute/EQ and concurrent voice/music checks passed. Fourteen environment classification checks and eighteen obstruction/cache checks passed. Warning-free HEMTT build compiled 335 SQF files and 11 PBOs. Package-Build verified all 17 files in Fieldlink-0.1.0.194.zip; compiled, included and packaged DLL hashes match. Build 193 sound quality was rejected by the user; build 194 still requires listening acceptance, including self-return, warehouses, streets/canyons, music near/far and moving through doors (MP-290 through MP-292). No commit, push or publish.

## 0.1.0.193: Environmental reflections and smoother acoustic paths (2026-12-14)

Added bounded receiver-local indoor reverb and outdoor reflection estimates for proximity voice, physical radio loudspeakers and music. Roof/same-building wall distances distinguish small rooms and warehouses; multiple structure/terrain directions produce street/canyon delays, while open ground stays dry. Closed vehicles use a small cabin profile. Local proximity microphone reflections are wet-only, follow playback gain, and never feed radio/network PCM. Self-return is available when hearing from the character; outdoor return emphasizes loud/shout speech. Headset radio, private phone and electronic intercom stay outside the effect.

Music/loudspeaker reflections are gentler nearby and blend up gradually with distance without extending audible range. Personal/master mute changes clear music tails. Native voice obstruction and music cabin/filter transitions are eased while preserving the accepted music panning behavior. Overlapping Zeus endpoints now report both obstruction paths through authenticated, bounded receive-only hints; the server retains range/cabin/curator enforcement and sends one selected frame. Hints expire and prefer the existing route unless the alternative is meaningfully clearer.

Ownership: new environmentProfile, environmentProbe, environmentTick, routeHints SQF functions and environment_audio.hpp in addons/voice; independent music integration in addons/speaker. No new directory, dependency, port, process or player-facing setting. Original implementation using existing engine geometry commands, no reference code copied. Geometry-to-reverb is an approximation, not exact source-to-surface reflection tracing. Frame-time impact and actual sound tuning need runtime review.

Validation: native reflection/routing/voice regressions passed, including authenticated obstruction feedback and expiry/range/cabin checks. Separate MP3 decode, music relay, panning, mute/EQ, WAN batching and concurrent voice/music tests passed without microphone or audible playback. Fourteen environment mapping and eighteen existing obstruction/cache checks passed. Warning-free HEMTT build compiled 335 SQF files and 11 PBOs. Package-Build verified all 17 files in Fieldlink-0.1.0.193.zip; compiled, included and packaged DLL hashes match. Documentation links and diff checks passed. No Arma listening or dedicated multiplayer validation claimed. Runtime checks: MP-290 through MP-292 and the three-player checklist. No commit, push or publish. The home-server issue remains separate: relay initialization succeeded; Windows Firewall/public endpoint checks await the host.

## 0.1.0.192: Zeus listening modes (2026-12-14)

Added client-selectable camera-only, camera plus character, and camera plus selected-unit listening, with a character-only off option. Proximity and radio transmission remain at the user's body. A selected player contributes their actual radio reception; a selected vehicle contributes intercom and built-in radio reception. Server-owned curator authorization, report expiry, receiver code/volume checks, single-copy radio delivery and mode/target queue cleanup protect the receive-only path. Voice, physical radio speakers and music use the selected spatial endpoint; music transport remains separate.

Owned by addons/voice with listening endpoint integration in addons/speaker. Three new SQF functions, no new folder, dependency, port or keybind. Original implementation; no reference source copied. Client option: Configure Addons > Fieldlink Client and Server > Client > Zeus hearing mode. Update server and clients together. Private calls are not mirrored. A camera does not activate unattended music. Overlapping endpoints choose one distance/cabin route before client obstruction testing, rather than comparing two fully raycast paths.

Validation: native synthetic/audio and authenticated relay tests passed, including camera/secondary routing, body transmission, selected player and vehicle radio, receiver code/mute, duplicate reception and expired access. Eighteen acoustic weighting/cache checks passed. HEMTT build passed without warnings (331 SQF files, 11 PBOs). Package-Build verified all 17 files in Fieldlink-0.1.0.192.zip; compiled, included and packaged DLL hashes match. Runtime acceptance remains MP-287 through MP-289, especially curator controls, selection updates, actual audio devices and multiplayer cleanup. No commit, push or publish.

## 0.1.0.191: OrBat and formation marker audiences (2026-12-13)

Added an OrBat app for every tablet role: company, platoon/type, squad or crew, then authenticated roster members. BFC creates, renames, removes companies and assigns platoons. Platoon leaders edit their own name/type and same-branch squad assignments; BFC can correct/reassign any same-side formation. Unassigned formations remain browsable. Assignments are mission-scoped, keyed by player UID, refreshed for late joiners, and protected by server-side identity, side, role and revision checks. Applied squad/crew membership is reused. Explicit OrBat parent assignments override native branch parentage for command audiences, without changing Arma groups or crew-seat rosters. Removed the old Command Overview platoon-link editor and request handler.

New markers record formation audiences: BFC to side, platoon leaders to their platoon, squad members to their squad. Squad markers do not automatically spill into sibling squads or the platoon. Squad/fireteam leaders may share their squad's markers to their own platoon or sibling squads within that platoon. Platoon leaders may share visible markers to specific platoons or the side; BFC can share to any same-side formation. Clients receive only allowed share targets, with server revalidation on commit. Formation audience keys follow current membership, including new squad members. Legacy markers retain compatible automatic audience resolution.

Owned by addons/tablet (orbat, orbatData, markerDefaultAudience, markerShareTargets functions and existing tablet UI). No new folder, dependency or native binary change. Offline SQF policy checks: 16 OrBat, 94 Commander, 181 marker workflow checks passed. Browser checks passed for company drill-down, member visibility, read-only roles, platoon edit restrictions, company creation/removal, and preserving edits during polls. Commander browser and navigation regressions passed. Warning-free HEMTT build passed (328 SQF files, 11 PBOs). Package-Build verified 17 files in Fieldlink-0.1.0.191.zip. Multiplayer authority, reassignment, late-join visibility and embedded Arma UI still require in-game validation. No commit, push or publish.

## 0.1.0.190: Persistent Debrief paging and automatic BFC marker sharing (2026-12-13)

Fixed drawing pagination and post-edit/undo refreshes omitting the Debrief flag, which reset server visibility to live view and removed history strokes. Drawing replies now echo their mode and clients reject stale replies from the other mode. Debrief entry is idempotent (sets true rather than toggling), with immediate sync on entry/exit. New Battlefield Commander BFT markers receive the side audience at server creation; edits preserve it, including after author disconnect. Other roles' defaults and private Op Board drafts are unchanged. Existing pre-update markers retain their stored audience.

Validation: diff checks and warning-free HEMTT build passed (324 SQF files, 11 PBOs); Package-Build verified 17 files in Fieldlink-0.1.0.190.zip. Runtime regression pending: >8 drawings across squads, repeated enter/exit, editing/undo during Debrief, delayed replies, and same-side/JIP visibility for new BFC markers while opponents remain excluded. No commit, push or publish.

## 0.1.0.189: Artillery computer target readability (2026-12-13)

Enlarged the artillery-computer request dot from 18 to 32 screen units with a 40-unit dark backing for contrast. Increased label size from 0.035 to 0.05 and used bold outlined text. Multi-point requests include Target 1/2/etc. Coordinates, request authorization, local-only drawing and freshness/cleanup rules are unchanged. No native changes. Warning-free HEMTT build passed (324 SQF files, 11 PBOs); Package-Build verified 17 files in Fieldlink-0.1.0.189.zip. In-game legibility at different zoom/UI scales remains to verify. No commit, push or publish.

## 0.1.0.188: Enemy artillery and mortar SALUTE markers (2026-12-13)

Added Enemy artillery and Enemy mortars directly to the Enemy SALUTE menu after armor. Both use formation selection, movement direction, timestamp/label and later formation/direction editing in BFT and Op Board. Renderer supports their formation overlays and arrows. Appended catalogue IDs 52/53 to preserve all existing marker IDs. Uses vanilla artillery icon and the already-packaged mortar icon; no new assets or dependencies. Diff checks and warning-free HEMTT build passed (324 SQF files, 11 PBOs); Package-Build verified 17 files in Fieldlink-0.1.0.188.zip. In-game placement/editing, menu fit and multiplayer sharing remain to verify. No commit, push or publish.

## 0.1.0.187: BFT marker sharing and display corrections (2026-12-13)

Infantry/commander snapshots now resolve vehicle-command crew specialty for artillery/mechanized symbols, matching Armor and All Units views; authorized mounted artillery also uses artilleryScanner. Marker context menus now offer Share > Side, Platoon or Squad. Squad lists page eight friendly formations at a time; platoon resolves current assigned membership on the server. Server validates session, side, current marker visibility and recipient targets. Visible markers can be shared by any logged-in role, but edit/delete/rotation still require author or battlefield commander. Removed the obsolete Command Overview share form and its local bridge. Sharing adds visibility rather than revoking existing recipients.

Removed explicit first-item focus; neutralized focus highlighting and kept menu labels white when disabled. Reduced the oversized corner readout font from 0.085 to a fixed 0.035, without map-scale multiplication; retained three-row spacing and corner bounds. Native zoom/UI-scale appearance still needs runtime confirmation.

Validation: JavaScript syntax, diff checks and warning-free HEMTT build passed (324 SQF files, 11 PBOs); Package-Build verified 17 files in Fieldlink-0.1.0.187.zip. Dedicated runtime checks pending: compare artillery across roles, own-platoon and selected-squad isolation, side sharing/JIP, forbidden edits by nonauthors, stale targets, menu focus and readout zoom/readability. No commit, push or publish.

## 0.1.0.186: Client radio audio settings grouping (2026-12-13)

Moved Transmit game background audio, Game background level, Radio background hiss and Radio voice processing into Configure Addons > Fieldlink Client and Server > Client. Registration remains client-only; variable names, defaults and saved preferences are unchanged. Updated current README/system/test instructions. No native changes. Diff checks and warning-free HEMTT build passed (324 SQF files, 11 PBOs); Package-Build verified 17 files in Fieldlink-0.1.0.186.zip. In-game category placement and saved-value retention remain to verify. No commit, push or publish.

## 0.1.0.185: Native infantry phone rope (2026-12-13)

Replaced the client Draw3D line-strip cable with one server-created vanilla rope per phone connection. A hidden, non-interactable vanilla PhysX endpoint follows the holder's left hand. Server records retain rope/endpoint handles for hang-up, replacement, death, disconnect, entering a vehicle, range failure and deleted-entity cleanup. Creation failure cancels the connection cleanly. The ten-metre hull-distance eligibility rule and intercom routing remain unchanged; rope length includes hull diagonal and slack so it does not become the range limiter. Removed the obsolete drawing handler. Declared vanilla rope and endpoint asset dependencies; no ACE Refuel dependency or imported assets.

Provenance: inspected ACE refuel takeNozzle and TFAR external_intercom as read-only usage references, plus Bohemia ropeCreate documentation. Original Fieldlink implementation uses built-in Rope and a hidden subclass of Land_Can_V3_F. No reference code copied.

Validation: source review and diff checks completed; warning-free HEMTT build passed (324 SQF files, 11 PBOs) and Package-Build verified 17 files in Fieldlink-0.1.0.185.zip. Runtime tests pending: endpoint/bone placement, thickness/slack, terrain collision, vehicle-locality changes, dedicated/JIP visibility, no tugging, and lifecycle cleanup. No commit, push or publish.

## 0.1.0.184: Game background audio enabled by default (2026-12-13)

Changed the client CBA default and runtime/UI fallbacks for Transmit game background audio to enabled. Players retain the local toggle and existing saved overrides are preserved. Updated setting help, README and system documentation. Capture remains limited to radio transmission with existing menu/music gates and unsupported-capture fallback. No native changes. Diff checks passed; HEMTT compiled 324 SQF files and built 11 PBOs. Fresh-profile defaults and saved overrides still require in-game verification. No commit, push or publish.

## 0.1.0.183: Compact transmit indicator (2026-12-13)

Changed gameplay transmission status to two lines: SR/LR: PRI/ADD, then CH: the selected transmit channel. Additional PTT follows the same precedence as the radio bridge. Reduced the overlay width and anchored it within 0.5 percent of the bottom-right safe-zone edges. Radio-panel readiness and background diagnostics remain available. No native changes. Diff checks passed; HEMTT compiled 324 SQF files and built 11 PBOs. In-game corner placement, readability and all four PTT bindings require validation. No commit, push or publish.

## Native audio source transparency (2026-12-13)

User confirmed retaining the automatic audio helper. Updated the public README with native helper, DLL, capture and music source links, startup disclosure and native build instructions. Allowed tools/Build-Native.ps1 through Git ignore rules; other tools remain excluded. No runtime changes or version increment. Diff checks passed; no build needed. New helper source and build script remain uncommitted; publication is pending. No commit, push or publish.

# Fieldlink development handoff

## 0.1.0.182: Radio feedback and actual game background audio (2026-12-13)

- Added local radio status to the radio panel and a compact gameplay transmit indicator. Reports actual local connection/audio/microphone/readiness state; does not infer delivery, channel mismatch, encryption failure or range from silence.
- Added client-local radio hiss and game-background controls under Fieldlink Radios > Audio. Hiss follows receive volume/ears and physical radio loudspeakers, independent of existing RF degradation. Actual game capture is off by default and has its own level.
- Added original process-specific Windows capture, band limiting and bounded radio-only mix. No desktop capture fallback, disk recordings, extra ports or TeamSpeak dependency. Proximity and phone frames retain microphone-only payloads. Menu/map/ACE interaction/arsenal/curator/mission-music gates and one-second stale-command expiry suppress background capture.
- Added bundled FieldlinkAudioHost.exe with automatic hidden desktop-shell startup outside the Arma process tree, bounded local shared-memory playback streams for voice and music, and idle exit after 15 seconds. No player-launched application, service, virtual audio device or elevation is required. Failed separation falls back to ordinary local playback with environmental capture disabled. Windows process-loopback support is required for actual background capture; other mods' audio inside Arma may also be captured.
- Native files remain in addons/voice/native; settings/status remain in addons/radios. Build/package tooling includes and requires the helper. No new folders. Original implementation informed by read-only TRE 1.1.0.1 sys_core radioBackgroundPFH/settings and Microsoft process-capture/shell APIs; no TRE source/assets imported. Jamming remains deferred.

Validation: native synthetic relay/audio regressions and hiss/mute/ear/invalid-level checks passed. Windows probe confirmed automatic helper startup, simultaneous 16/48 kHz playback, actual process capture and exclusion of separated playback (captured energies 15 versus 1.4139e9). Helper idle cleanup observed. Missing-helper fallback played silence for three seconds with zero underruns. Warning-free HEMTT build passed (324 SQFs, 11 PBOs); Package-Build verified 17 files in .hemttout/Fieldlink-0.1.0.182.zip. In-game and dedicated multiplayer tests remain MP-286. No commit, push or publish.

## 0.1.0.181: Acoustic obstruction refinement (2026-12-13)

- Changed shared physical-sound obstruction for proximity voice, world-space radio loudspeakers, music and their AI hearing probes. Small or narrow props contribute less than walls; three offset probes remain, with slightly wider spacing. Object identity prevents nearby unrelated surfaces being merged.
- Source attachment and vehicle resolution exclude the emitter's own vehicle shell from intervening-obstacle tests. Existing cabin muffling remains separate. Same-cabin sounds do not cross their own shell.
- Voice obstruction cache now invalidates for source identity, attachment, vehicle/turned-out context and endpoint movement. Music smoothing history resets on those context changes rather than retaining the previous cabin/exterior result.
- Unchanged: radio RF terrain/path loss, headset reception, phone/intercom routing, jamming and cabin opening/muffling policy. No native DLL or dependency changes.
- Provenance: read-only Reference/TRE, extracted version 1.1.0.1 with no Git revision, specifically sys_core/fnc_findOcclusion and sys_signal antenna/cache concepts. New Fieldlink weighting and cache logic are original, with no TRE code or assets imported. Values are gameplay approximations, not material-acoustics measurements. Jamming review remains deferred.

Validation: 18 production weighting/cache checks and 59 speaker policy/acoustic checks passed. Warning-free HEMTT check and build passed (324 SQFs, 11 PBOs). Package-Build verified 16 files in .hemttout/Fieldlink-0.1.0.181.zip. Engine raycasts, perceived sound and multiplayer transitions remain in-game checks (MP-285). No commit, push or publish.

## 0.1.0.180: Nearby personal music controls (2026-12-13)

- Added ACE Self Interaction > Equipment > Nearby Music. Available to conscious living players when a playing source is within 200 m, without owning a speaker/tablet or sitting in the source vehicle. Covers other players' belt speakers, ground speakers and vehicle radios.
- Existing scroll action now uses the same Nearby Music entry path. Opens the nearest playing source; the source dropdown is now on Music directly above Your Volume, rather than hidden in Settings.
- Nearby entry uses personal-listening mode: no claim heartbeat, release, or shared playback commands, even when the listener is physically close. Shared controls are disabled. Per-source volume/mute and persistent music-source player mute remain local and usable. Normal speaker/vehicle control entry remains unchanged.
- Source switching retains listening-only mode. No new folders, functions, dependencies, settings or DLL changes. Preserved earlier work. User confirmed build 179 BFT readout layout is satisfactory in-game; unchanged here.

Validation: browser regressions pass after updating the test for the moved dropdown, including selecting sources without control authority, personal volume/mute and both themes. HEMTT build passed without warnings (323 SQFs, 11 PBOs); Package-Build verified 16 files in .hemttout/Fieldlink-0.1.0.180.zip. ACE discovery, another player's moving belt speaker, respawn and two-listener isolation remain in-game tests. No commit, push or publish.


## 0.1.0.179: Spaced readout for six- and ten-digit grids (2026-12-13)

- User screenshots confirmed build 178 text is visible but vertically cramped. Latest request supersedes the previous red-box width limit.
- Widened the bottom-right panel to 340 screen pixels (bounded to 34% of map width), with 84-pixel height. Three rows now pair each grid with its ASL altitude, followed by distance/bearing. Both six- and ten-digit grids retain their full precision.
- Retained the larger 0.085 bold white font and dark translucent backing. Row pitch increased from 14 to 26 pixels, with 16-pixel center margins at top/bottom. One-pixel corner inset retained.
- No new files, dependencies, settings or DLL changes. Preserved unrelated workspace work.

Validation: diff check and warning-free HEMTT build passed (323 SQFs, 11 PBOs). Package-Build verified 16 files in .hemttout/Fieldlink-0.1.0.179.zip. Native readability at both grid precisions, large/negative elevations and different UI scales remains an in-game check. No commit, push or publish.


## 0.1.0.178: Compact, legible map readout (2026-12-13)

- User confirmed build 177 text renders, but is too small and its panel exceeds the requested red-box footprint.
- Reduced panel width from 380 to at most 148 screen pixels (also bounded to 14% of map width), retaining 78-pixel height and one-pixel corner inset.
- Increased native map font size from 0.04 to 0.085, switched to bold white text and darkened the translucent background. Five compact lines show YOU grid, player altitude, CUR grid, cursor altitude, and distance/bearing. Bearing uses a degree symbol to save space; both altitudes remain labeled m ASL.
- Map focus behavior and coordinate calculations unchanged. Preserved other workspace changes.

Validation: diff check and warning-free HEMTT build passed (323 SQFs, 11 PBOs). Package-Build verified 16 files in .hemttout/Fieldlink-0.1.0.178.zip. Legibility, long 10-digit grids, native UI scaling and screenshot footprint need in-game confirmation. No commit, push or publish.


## 0.1.0.177: Map readout rendering correction (2026-12-13)

- User runtime screenshot showed build 176's panel with no visible text. Replaced zero-size/empty-texture edge-anchored labels with non-zero drawables and centered text anchors inside the panel. Three explicit text lines replace newline splitting.
- Panel now uses projected corner triangles instead of an icon-sized rectangle, placing its right and bottom edges one screen pixel inside the map. This avoids icon-size scaling changing the intended bounds. It stays in the native map draw layer and cannot be covered by map focus.
- Existing player/cursor grid, altitude, distance and bearing values are unchanged. Earlier workspace work preserved; no new files, dependencies or native DLL changes.

Validation: diff check and warning-free HEMTT build passed (323 SQFs, 11 PBOs). Package-Build verified 16 files in .hemttout/Fieldlink-0.1.0.177.zip. Native text visibility, UI scaling, focus, pan/zoom and map-type switching still require in-game verification. No commit, push or publish.


## 0.1.0.176: Reopen the last tablet app (2026-12-13)

- Closing and reopening the tablet during a logged-in mission session now returns to the last successfully opened app instead of Home. Selecting Home deliberately makes Home the next destination.
- Current permissions are checked before reopening; unavailable apps fall back to Home. Login/branch/profile screens are not saved as apps. Login behavior is unchanged. This remembers the app, not temporary dialogs, selections or unsaved form state; existing BFT view saving remains unchanged.
- Back history still starts fresh for each opening. Memory is client-local and mission-session only, with no profile writes, new dependencies, settings or keybinds. Preserved unrelated workspace changes.

Validation: production navigation tests pass, including permitted-app restoration, revoked access, invalid/login destinations, fresh history and existing Back behavior. HEMTT build passed without warnings (323 SQFs, 11 PBOs); Package-Build verified 16 files in .hemttout/Fieldlink-0.1.0.176.zip. Native close/reopen testing remains required. No commit, push or publish.


## 0.1.0.175: Pinned support requests (2026-12-13)

Implemented in addons/tablet. No new folders, dependencies, player keybinds, server commands or native DLL changes. Earlier workspace changes preserved.

- Eligible recipient pilots can pin one assigned CAS, Medevac, Transport or Air Resupply request to a compact, non-interactive gameplay overlay. Artillery recipients can pin their fire mission too, including with the artillery computer disabled. Pinning a different request replaces the previous HUD selection. Unpin is in the request detail page.
- Overlay shows request/status, requester, labeled location grids and a bounded summary of form details. Long lines are abbreviated; full details stay in the tablet. It hides while the tablet, map or artillery computer is open. Existing support synchronization updates it after closing the tablet.
- Artillery request details offer Add to Artillery Computer / Remove from Artillery Computer. One selected request's location dots are drawn locally when the native artillery computer opens. No global markers, automatic aim/fire or bypass of a disabled artillery computer. HUD pinning remains available regardless of computer availability because the engine exposes whether it is open, not a reliable getter for enableEngineArtillery.
- Provider UID, side, current role/capability and live request state govern eligibility. Completed, cancelled, unable, removed or no-longer-eligible requests clear their selections. Death, logout, side change and lost tablet clear pins; stale synchronization hides them. No persistence across reconnects and no cross-player pin broadcasts.

Validation: 23 production SQF permission/lifecycle checks and support browser regressions passed, including pin/unpin payloads, artillery-only controls and permission changes. HEMTT check/build passed without warnings (323 SQFs, 11 PBOs). Native HUD layout, artillery-map discovery/drawing, mission-disabled computer fallback and dedicated-server updates still require Arma tests. Package-Build verified all 16 files in .hemttout/Fieldlink-0.1.0.175.zip. No commit, push or publish.



## 0.1.0.174: Readable map corner and personal music mutes (2026-12-13)

Implemented in addons/tablet and addons/speaker, with BUILD 174 in addons/main. Existing changes preserved. No new folders or native DLL changes.

- Replaced the separate map readout control with three larger outlined text lines drawn last in the native map layer, right-anchored inside a translucent corner panel. Map focus/panning cannot cover the readout; it remains fixed to the bottom-right screen corner as the map moves. Removed the obsolete RscText overlay class and control.
- Portable speakers take damage, with empty destruction effects and no fuel explosion. Server EntityKilled deletes only portable speaker props. EntityDeleted revokes the music grant for any registered emitter, including packed props. The server tick removes dead props as a fallback. Vehicles retain normal destruction behavior; their music grant is revoked, not their vehicle deleted by this code.
- Added client-only Mute/Unmute This Player's Music beside Mute for Me. It follows the music source's UID across portable speakers, vehicle radios, handoffs, renamed players and reconnects. It does not follow the aux controller when someone else's library is playing. Preferences persist in profileNamespace; Settings lists muted players and allows unmuting even when the player is offline. Nearby source labels include the music supplier's name.
- Local gain applies player mute together with per-emitter mute/volume on both known and received emitters. A new source replacing a muted source restores its existing personal emitter volume unless that emitter itself was muted. No voice/radio communication, shared playback controls, other listeners or AI hearing settings are changed.

- Music-only obstruction tuning: outdoor partial cover uses half the previous range penalty, 40% of the previous filter strength and 30% of the previous volume loss. Time-based easing (0.45-second response) reduces abrupt changes from brief geometry hits. Sustained building/terrain obstruction retains its full target response. Native closed-cabin leakage, voice and AI hearing behavior are unchanged.

- Refresh Music now has a dedicated visible library-header button and is classified as a client-local action, available even without playback control. It invokes the existing local rescan and does not issue a new Play/library command or replace the active shared queue. Newly discovered songs can be selected after scanning.

- Fixed Ctrl/Alt-only marker bindings: CBA stores the modifier itself as held. Both native key events and saved binds now normalize the base modifier consistently, while preserving additional modifiers and rebound keys. Rotation and Op Board resizing use the same matcher. Source verified against CBA keybinding/fnc_addKeybind.sqf lines 111-132 (CBATeam/CBA_A3); no CBA source was copied.

Validation: HEMTT check passed (321 SQFs); 179 marker workflow, geometry and modifier-binding checks passed; existing speaker playback, cabin and ownership checks plus 11 source-identity mute checks and 7 music-obstruction/easing checks passed; browser tests cover listener access without control authority, mute/unmute UI, safe names and empty-list state. Destruction, actual audio, corner readability and dedicated/JIP behavior need runtime verification. HEMTT build passed without warnings, producing 11 PBOs. Package-Build.ps1 verified all 16 files in .hemttout/Fieldlink-0.1.0.174.zip. No commit, push or publish.

## 0.1.0.173: Marker controls and expanded BFT map (2026-12-13)

Implemented in addons/tablet, with BUILD 173 in addons/main. Preserved earlier uncommitted work. No new folders, DLL changes or runtime dependencies.

- Native marker menu rows now reserve a measured icon gutter instead of space-prefixed text. Formation overlays are positioned above the main symbol in screen space. Dot defaults to black.
- Single-click an owned shared marker or any same-side Fieldlink shared marker as Battlefield Commander for Edit/Delete. The authoritative server still enforces author/commander and revision checks. Removed always-visible Edit/Delete toolbar controls. Phase-hidden shared markers are excluded from hit testing.
- Op Board selection exposes color and a Move marker button. Ctrl-drag points the marker toward the cursor; Alt-drag resizes. Controls remain rebindable in Configure Controls > Configure Addons > Fieldlink > Tablet. Regular BFT permits arbitrary Arrow/Ambush rotation with the same binding, without a compass prompt. Enemy SALUTE movement selection remains separate from plan icon rotation.
- Satellite styling follows the supplied cTab base GUI map settings, including imagery alpha and terrain/road colors. Map type swaps two initialized native map controls while preserving center, zoom and current planning state, without reloading the tablet browser.
- Expanded BFT into the former footer. Removed BFT CONNECTED. Position, altitude, range and bearing use a compact translucent gray native readout at bottom-right. The readout is non-interactive. Active-order actions and contextual instructions remain in a separate conditional bottom-left overlay.
- Friendly AI tracking remains server-controlled, off by default, available to all tablet roles and branches when enabled, subject to the viewer's group-display preference. No rank gate was added.

Validation: 157 production SQF marker workflow/gesture checks and reference-artwork hashes; 8,405 tablet validation checks; 94 commander checks; Commander and tablet browser regressions. Native UI scaling, mouse focus, modifier rebinding, satellite appearance, author/commander permissions and dedicated/JIP replication remain Arma tests (MP-268 through MP-271). Final HEMTT build 0.1.0.173 passed without warnings (318 SQFs, 11 PBOs). Package-Build verified all 16 files in .hemttout/Fieldlink-0.1.0.173.zip. Navigation and diff checks also passed. Arma game/server were closed, with only the launcher running. No commit, push or publish.

## 0.1.0.172: cTab marker workflow and planning fixes (2026-12-13)

Implemented in addons/tablet; BUILD 172 and modifier constants in addons/main. Earlier speaker, phone, command and support changes remain intact. No new folders, native DLL changes or runtime dependencies.

- Replaced the intrusive HTML marker form with compact native map menus for BFT and Op Board. Same cTab progression: category, enemy type, formation, movement compass; singular infantry offers weapon types. Medical, General, Command and control, Manoeuvre and Sustainment categories use the reference artwork. Added the requested direct Dot shortcut and utility category. General Dot/Circle retain timestamp and A-F prefix choices; labels can be edited. Coordinates and timestamp are captured when opening the menu. Menus clamp inside the map and disable map input while open.
- Symbols now use real formation overlay textures and movement arrows with legible screen-sized labels. Movement heading is separate from the optional plan icon rotation (marker field 9). Older five/nine-field records remain readable. Arrow and Ambush placement offers bearing selection for every role; their ordinary BFT rotation can also be adjusted with the rebindable hold-and-drag control. Shared author/Commander and revision checks remain authoritative.
- Select a private-plan marker to reveal the contextual color, move/rotate/resize, edit-label and delete tools. Ctrl-drag rotates, Alt-drag resizes by default; Configure > Controls > Configure Addons > Fieldlink > Tablet exposes both bindings. On-screen tools are alternatives. Rotation wraps and scale is clamped to 0.5-3. Changes remain private until saved and published. Regular BFT does not expose color/resize controls.
- Fixed Load/create private draft being held behind a focused button. Only active text entry suppresses replacement of draft inputs; buttons no longer block the loaded editor.
- Configure Addons > Fieldlink Tablet > Roles and BFT: Track friendly AI groups, default off, mission-wide/server-enforceable and runtime-changeable. Shows one living leader/vehicle for same-side entirely AI-controlled groups across branches, honoring normal group-marker display preferences. Mixed player groups are excluded and represented vehicle objects are deduplicated. No enemy-side tracks.
- Aux policy reviewed, unchanged: sole occupant can control; otherwise driver defaults to controller and can pass/reclaim aux. Current valid aux holder controls shared playback. Tablet rank grants no override. Music buffering remains deferred by user; phone cable needs runtime retest.

Provenance: read-only Reference/CTAB extracted snapshot declares 2.7.0.0, no independent Git revision. Studied markerMenu controls/load, userMenuSelect, translateUserMarker and drawUserMarkers. Riouken/Gundy credited in source, packaged attribution and root LICENSE. Copied only used marker textures, verified SHA256 against reference; no cTab networking, encryption, whole tablet shell or UAV camera lock action imported. Fieldlink permissions, private drafts and UAV app remain their own systems. Reference unchanged.

Validation: 144 production SQF marker workflow/gesture checks and copied-artwork checks; 8,405 tablet validation checks; 94 commander checks; 138 organization checks; main tablet, Commander and hierarchy browser regressions; navigation tests. Draft load with focused button and contextual toolbar fit are covered. Final validation: HEMTT 0.1.0.172 completed without warnings (318 SQFs, 11 PBOs). Package-Build verified all 16 archive files in .hemttout/Fieldlink-0.1.0.172.zip. PBO inspection confirmed the native menu functions, all 26 copied marker textures and attribution file are packaged. Arma game was not running during packaging (launcher only). No native DLL source changes were needed. Native menu drawing/focus, actual modifier dragging and dedicated/JIP remain runtime checks, MP-263 through MP-267. No commit, push or publish.


## 0.1.0.171: Multiplayer review follow-through (2026-12-12)

Implemented in addons/tablet, addons/speaker and addons/voice, with shared version in addons/main. Existing local work is preserved. No new folders or dependencies.

- Map markers now accept rotation/heading, color and visual scale independently of formation size. Blank labels stay blank. Both live BFT and private plans use one renderer, with formation indicators above and compact compass direction below non-directional icons. Double-click a private-plan marker to edit its style in place. Older five-field plan markers still render with defaults.
- Auto phase selection follows the occupied polygon, including backward travel. Current phase wins overlaps; otherwise the first matching phase in plan order wins. Outside all areas retains the last phase. After death/respawn, Auto waits until the player has left the respawn area before detecting a new occupied area. Manual selection explicitly resets that guard.
- Clear phases removes only the viewer's operation overlays. Debrief shows every phase of the selected published plan plus nondeleted same-side shared markers/drawings, without exposing private drafts or enemy-side data. Live markers and drawing segments in inactive phase areas are hidden; geometry outside every phase stays visible. Cached clipping avoids recomputing every frame.
- Marker visibility now follows current applied formations, with leaders seeing subordinate markers and BFCs seeing the side. Command Overview offers Share marker: formation leaders share to their own formation; BFCs choose a person, formation, branch or entire side. Server checks restrict authorship edits, visibility and audience. Debrief visibility does not grant republishing authority. Non-BFC sharing does not expose other squads' markers.
- Command Overview now shows branch / formation / member drill-down using tablet assignments. Platoon and other formation leaders get their own subtree. Command Team rosters remain separate; no Arma groups are merged. Announcements and Infantry platoon-link assignment remain BFC-only. Fixed a side-value/string mismatch that hid support requests in the overview.
- One initial Artillery Fire Mission replaces separate Adjust Fire and Fire for Effect entries. Adjustment, Fire for Effect, Repeat and observer End Mission remain updates to the same accepted request. Start a fresh mission on upgrade; do not hot-swap a running mission's old support records.
- Added a local Refresh Library button. Rescan keeps native track indices and playback state, refreshes folder playlists and discovers added MP3s. Music paths remain local. Hatch animations and turned-out occupants reduce cabin muffling without enabling exterior speakers or changing the closed-cabin range cap. Static model-only open windows remain deferred as requested.
- Infantry phone has a local segmented cable visualization between the vehicle and handset holder, driven by replicated connection state. It has no physics/towing force, handset model or new input action. Normal ACE pickup and the existing server-owned range/death/disconnect cleanup remain. Asset placement and occlusion need in-game review.

Validation: 8,386 tablet checks; 94 commander geometry/phase/audience/style checks; 56 support checks; 138 organization and 18 Armor checks; speaker playback, opening, controller and seat-policy suites; tablet/support/commander/hierarchy/organization/Armor/branch/speaker browser suites; navigation; native voice suite; native music suite including rescan, stable indices, local decode, concurrent voice/music, batched WAN frames and silent output rendering. Automated tests are not multiplayer validation. HEMTT build 0.1.0.171 passed without warnings (313 SQFs, 11 PBOs). Package-Build verified all 16 files in .hemttout/Fieldlink-0.1.0.171.zip.

Remaining runtime checks: MP-254 through MP-262 and the build 171 three-player pass. Reported aux-control differences and intermittent buffering have no established cause from the recording; no speculative transport rewrite is claimed. Repeat with identical packages and client/server diagnostics. No commit, push or publish.


## 0.1.0.170: Support workflow fixes from multiplayer recording (2026-12-12)

Specialty-change alerts now carry their request key and expose Approve/Decline directly in Alerts for squad leaders. They no longer route leaders to the permission-restricted Support app. Server checks pending request, side, designated current leader and current RTO assignment; stale or transferred requests return an error. Approval selects the requested specialty, with feedback to the leader and notification to the requester. This does not grant general Support access to leaders.

Starting/editing a draft and returning from map selection clear stale history selection. Browser startup restores authoritative draft fields/locations and selects the composer when no history entry is requested. Confirm and Back retain the draft; submission still requires Send. Validation retains its boolean interface for existing callers and adds server-generated explanatory errors for missing fields, map points, invalid data, smoke colors and Medevac totals/equipment. Artillery no longer receives patient-total guidance for a missing description.

Added native mouse-wheel forwarding for Support/JTAC/FO with browser scroll-target selection and duplicate-event suppression. Existing textarea/form scrolling and unchanged-state refresh preserve position. No new folders, dependencies, keybinds or services; implementation remains in addons/tablet, version in addons/main. Prior uncommitted work preserved.

Validation: 56 support policy/validation tests and Support browser regressions passed, including direct leader approval actions, unauthorized button exclusion, map-return draft restoration and native/DOM wheel paths. Existing 8,386 tablet tests, main browser suite and navigation tests passed. HEMTT build passed without warnings: 310 SQFs, 11 PBOs. Package-Build verified all 16 files in Fieldlink-0.1.0.170.zip. Dedicated approval delivery, revoked-duty races, map confirmation and native wheel focus remain runtime retests. No commit, push or publication.

Scope deliberately excludes requested Op Board redesign, marker editing, cable art, turn-out acoustics and unconfirmed matched-build music issues. Review evidence: C:/Users/salle/Downloads/Fieldlink-2026-12-12-test-findings.txt. Spoken test requests are captured there, not treated as completed features.


## 0.1.0.169: Polygon phases and interaction cleanup (2026-12-12)

Replaced rectangle authoring with polygon outlines, up to 128 points. Close at Start, select then relocate a vertex, delete selected, undo or clear. Invalid crossing/degenerate outlines cannot be confirmed. Thick boundaries, numbered handles, cursor preview segments, translucent triangle fills and distinct phase colors provide feedback. Confirm keeps BFT open; Complete Phase Placement returns to the phase list after the pending outline is confirmed or cleared. Edit Boundary updates existing phases without duplication. Existing mission rectangles are read as four corners; obsolete rectangle editing controls, keybinds and held-key code were removed.

Concave polygon containment now drives marker inclusion and alive-exit progression. Segment splitting preserves disjoint drawing pieces; cached triangulation supplies the fill. Preview framing uses polygon bounds. Publication and private-draft access remain unchanged. Private marker placement has Enemy and Utility tabs, including Dot, Objective, Flag, Arrow, Ambush, Destroy, Start, End, Pickup, Join, Warning and Unknown. Existing IDs stay stable; ordinary BFT placement choices remain unchanged. Both ordinary and Op Board marker labels have larger screen-sized outlined text.

Infantry phone pickup moved under ACE Main Actions. Removed its hint notifications and displaced rear-right anchor function. Pickup reach and the 10 m connection limit now measure from vehicle bounds. Existing armor eligibility, single-holder authority and cleanup remain. Ownership stays in addons/tablet and addons/voice; no new folders or dependencies. Public drawTriangle syntax checked at https://community.bistudio.com/wiki/drawTriangle ; no STX code copied.

Validation: 8,386 tablet checks, 76 commander geometry/access/progression/editing checks, navigation stack, Commander browser and main tablet browser passed. Tests cover concave clipping/fill, both windings, crossing rejection, 128 vertices, point edits and prior rectangle records. HEMTT build passed without warnings, 310 SQFs and 11 PBOs. Package-Build verified all 16 files in Fieldlink-0.1.0.169.zip. Native Arma input/rendering, ACE model bounds and dedicated/JIP remain pending. Earlier changes preserved; no commit, push or publish.

## 0.1.0.168: Infantry handset and tablet Back (2026-12-12)

- Added a rear-right infantry phone interaction for LandVehicle assets classified as armor by the existing voice profile (Tank/Wheeled_APC_F inheritance or the existing explicit armor profile). Ordinary cars/trucks and aircraft are excluded. ACE pickup appears at a model-relative rear-right point; ACE Self Actions offers Hang Up. Without ACE, nearby scroll actions provide pickup/hangup. Pickup requires 3 m reach; the live connection stays valid up to 10 m from that same handset point.
- One server-owned user per vehicle. Server checks caller ownership, living/on-foot/conscious state, eligible vehicle and range. Death, incapacitation, entering a vehicle, leaving range, disconnect and destruction/deletion release the handset. Voice-only virtual cabin membership feeds the existing authenticated native intercom path; physical position, music acoustics and outside proximity speech remain unchanged. No phone UI must remain open, no new port, DLL protocol or hard ACE dependency. No handset model/animation or physical cable is added.
- Tablet header Back walks the last-opened app stack, including Home. Navigation avoids refresh duplicates, bounds history to 32 entries and skips apps whose access was revoked. Login/branch flow clears history. It retains ordinary page teardown for cameras/map views and draft focus when returning to Op Board. History lasts for the current tablet opening.
- Ownership: handset functions in addons/voice; navigation in addons/tablet; shared constants/version in addons/main. Prior uncommitted changes preserved. No new folders or third-party source transfers.
- Validation: native voice suite including both-way handset intercom, other-vehicle isolation and hangup policy passed; native extension compilation validated without replacing the unchanged staged runtime DLL. Navigation SQF-VM, main tablet browser and Commander browser checks passed. HEMTT compiled 310 SQFs and 11 PBOs without warnings. Archive verified all 16 files. ACE positions, 10 m lifecycle and dedicated two-player audio remain runtime QA, MP-246/247. No commit, push or publish.


## 0.1.0.167: Rotatable Op Board phase areas (2026-12-12)

- Phase selection stays editable after mouse release. Drag outside to create a box, inside to move, hold Left Ctrl to rotate or Left Alt to resize, then Confirm Phase. Cancel discards the pending selection. On-screen Rotate/Resize tools are also available; shortcuts are rebindable in Configure Addons > Controls > Fieldlink > Tablet.
- Phase data keeps its existing four unrotated bounds and adds an optional clockwise angle. Legacy four-value phases remain valid. Drawing clipping, marker inclusion, visible boundary, preview framing and alive-exit auto progression use the same rotated geometry.
- Owned by addons/tablet, with key constants and BUILD in addons/main/script_macros.hpp. Studied Reference/STX/stx_sdf/z/stx/addons/sdf/functions/fnc_manageMap.sqf and fnc_gridCtrlMap.sqf read-only for interaction behavior. No STX source copied or runtime dependency added. CBA getKeybind return shape verified against its upstream source.
- Validation: 57 SQF-VM commander checks, Commander browser tests, main tablet browser tests, diff checks and HEMTT build passed. Build compiled 304 SQFs and 11 PBOs without warnings; package verified all 16 files. No Arma runtime test claimed. Multiplayer/native-input checks are MP-245.
- Preserved prior uncommitted speaker/theme work. No commit, push or publish. Infantry phone and static-open-window vehicle exception were not implemented in this change.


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


## 0.1.0.140: Five approved tablet alert tones (2026-12-10)

Added the five user-approved original synthesized previews as alert6 through alert10: Double Chime, Triple Ping, Low-High, Pulse Call and Descending Chime. Shared alert choices now total ten for General, MASCAL and Command alerts. UI displays descriptive names for the new options; existing Tone 1-5 labels and IDs are preserved. Existing text-message sounds, phone sounds, category routing, one-shot playback, mute and per-alert volume remain unchanged. Preview and saved-profile validation accept all ten indices, retaining old saves without migration. Audio stays in addons/tablet/sounds; no new folder or dependency.

Validation: converted approved WAV previews to mono Ogg Vorbis, decoded each and compared with its approved source (correlation above 0.9999), and verified no clipped samples. 8375 profile/role/marker/grid checks passed, including every new tone in all alert slots and rejection of invalid indices. Existing tablet browser suite and focused checks of all five choices in all three alert dropdowns passed; text choices and preview events remain intact. In-game playback, perceived loudness, saved selections and notifications on a dedicated server remain runtime checks.

Repository now has Git metadata: Dev tracks origin/Dev at Badger-190/fieldlink. Started with a clean working tree. Docs, tools and AGENTS.md are user-excluded and remain local; none were force-added. No commit, push, installed-mod replacement or publication.


Package verification: HEMTT exited 0 for 0.1.0.140 (279 SQF files, 11 PBOs). All 14 archive entries checksum-verified in .hemttout/Fieldlink-0.1.0.140.zip. Extracted each new tone from the tablet PBO and byte-compared against the verified source asset. Git diff whitespace checks passed. Runtime playback remains pending; nothing installed, committed or pushed.


## Multiplayer test tracking and tablet jamming policy (2026-12-10)

Added Technical/Multiplayer-Test-Tracker.md with 188 unchecked acceptance/regression cases, stable IDs, status and notes, session/attempt logs and a fix/retest queue. Consolidates the detailed tablet QA checklist with earlier systems. All cases remain Not tested pending recorded runtime evidence. Tablet communications intentionally remain unjammable; future tablet jamming is deferred. No gameplay changes or version increment. Documentation links, case IDs and initial statuses checked; no build needed. Existing sound implementation changes preserved. Docs remain locally excluded from Git; nothing committed, pushed or published.


## 0.1.0.141: Personal rescue beacon (2026-12-10)

Added Green/Grey personal inventory beacons within addons/beacon using the user-supplied model/textures, preserved read-only. Derived game scale is 100 mm tall by 71 mm wide. Ground/belt deployment, packing, movement preview, red toggle and IR SOS use server-authorized item/lifecycle operations. Hidden side-bound inventory variants preserve the original signal audience through theft and repacking. Current activator death or disconnect stops transmission; another player can reactivate without recoding. Vehicle beacon equipment behavior is retained. No new folder, external asset or speculative setting; CBA item dependency explicitly declared.

37 production SOS timing tests and Blender export/LOD validation passed. Green texture preview inspected; both texture variants exported. First HEMTT build passed 285 SQFs and 11 PBOs. Added MP-189 through MP-203 to the multiplayer tracker for actual inventory/locality, theft, belt/NVG visuals, death and JIP testing. Runtime behavior is not yet accepted. Documentation: Systems/Personal-Rescue-Beacon.md includes provenance hashes and engine references. Existing 0.1.0.140 alert changes preserved. Nothing installed, committed, pushed or published.

Final validation: HEMTT exited zero, 285 SQFs and 11 PBOs. Package-Build verified all 14 files in .hemttout/Fieldlink-0.1.0.141.zip. Extracted personal textures/icons match source SHA-256; both packed models have binarized ODOL headers. Green and Grey textured previews inspected. Documentation links, 203 unique test IDs, Discord length and Git whitespace checks pass. Runtime inventory/locality, theft, belt fit and IR/red light acceptance remain pending.


## 0.1.0.142: Personal beacon ACE interactions (2026-12-10)

Added optional ACE controls in addons/beacon: deployment and belt actions directly on ACE_SelfActions, deployed object actions on ACE_MainActions, never Equipment. Personal client tick selects ACE registration when ace_interact_menu is loaded and suppresses its scroll registration. Without ACE the existing scroll controls remain. Once-per-client class registration supports respawn without duplicates; server authorization is unchanged. Model appearance user-confirmed; runtime ACE menu/locality verification remains pending in MP-204 and MP-205. Existing unrelated alert/beacon changes preserved. No new dependency, folder, commit, push or installed-mod replacement.

Validation: HEMTT exited zero, compiled 286 SQFs and built 11 PBOs. Package-Build checksum-verified all 14 archive files in .hemttout/Fieldlink-0.1.0.142.zip. Main ACE paths/no Equipment nesting, 205 unique tracker IDs, Discord length and Git whitespace checks pass. Actual ACE interactions and dedicated/JIP remain pending. Nothing installed, committed or pushed.


## 0.1.0.143: Ground beacon accessibility (2026-12-10)

Personal ground beacons retain scroll controls with ACE, supplied on the player for the nearest eligible device so aiming at the small mesh is unnecessary. Menu labels include the explicit beacon ID and callbacks bind to that object. Shared five-meter reach is enforced by the server and ACE object menu; the ACE main node is raised 35 cm. Inventory/belt self controls remain ACE when loaded and scroll without ACE. Removed old per-object personal scroll registration; model dimensions are unchanged. Added MP-206/207. No new folder, dependency or CBA setting. Runtime tall-grass/multiple-device behavior awaits testing. Existing unrelated work preserved; no installed-mod change, commit or push.

Validation: HEMTT exited zero, compiled 286 SQFs and built 11 PBOs. Package-Build checksum-verified all 14 files in .hemttout/Fieldlink-0.1.0.143.zip. Git diff whitespace checks, 207 unique test IDs and Discord length pass. Tall-grass interaction, native ACE node placement and concurrent pickup still require in-game validation.


## 0.1.0.144: Helmet camera inventory icon (2026-12-10)

Replaced only fieldlink_helmetCamera's GPS/tablet inventory picture with CTAB's exact helmet-camera inventory icon. Copied unchanged from Reference/CTAB/ctab_cTab/cTab/img/cTab_helmetCam_ico.paa to addons/tablet/ui/helmet_camera_icon.paa; source and destination SHA-256: c8c8a2107124e326fdfc74f85bd5607f6677cdd9e36aff6b38bdb0d6b734dee9. Reference snapshot has no source Git revision available. Local CTAB config identifies this as the ItemcTabHCam picture. User explicitly confirmed permission to use this asset with no credit required on 2026-12-10; imported on that stated permission, without changing the project's general license. No CTAB code, runtime dependency, model or other assets imported. Original reference remains unchanged. Generated alternative was not integrated.

Decoded preview inspected and byte equality checked. Inventory/Arsenal appearance pending in game. Tablet item icon and helmet-camera functionality unchanged. Existing unrelated work preserved. No new folder, commit, push, installation or publication.

Validation: HEMTT exited zero, 286 SQFs/11 PBOs. Package-Build verified 14 files in Fieldlink-0.1.0.144.zip. Extracted packed helmet-camera icon matches the reference and source byte-for-byte. Git whitespace checks, 208 unique QA IDs and Discord length pass. In-game inventory/Arsenal display remains pending. Nothing installed, committed or pushed.


## 0.1.0.145: Mod logo (2026-12-10)

Converted user-selected E:/Arma/Ironburrow Mods/UI/branding/fieldlink-logo-icon.png to a 512x512 transparent include/logo.paa. Source artwork preserved. Mod metadata now references logo.paa for picture, logo, logoOver, logoSmall and overviewPicture; HEMTT includes it at package root. No gameplay change or new folder. User reports the preceding changes working; this does not mark the full dedicated checklist passed. PAA round-trip dimensions/transparency checked; launcher/Expansions appearance pending. Nothing installed, committed, pushed or published.

Validation: HEMTT exited zero, 286 SQFs and 11 PBOs. Package-Build verified 15 archive files in Fieldlink-0.1.0.145.zip. Root logo.paa and mod.cpp match source byte-for-byte. PAA preview inspected with alpha intact; Git whitespace and Discord length checks pass. Launcher/Expansions runtime display remains pending.


## 0.1.0.146: Personal beacon ACE submenu (2026-12-10)

Grouped inventory deployment and belt controls under Personal Rescue Beacon at the main ACE self-interaction level. Inventory actions are Place on ground and Attach to belt; hidden while a belt beacon is attached. Belt controls are Stop signal (Start signal when stopped), Toggle red light, Pack to inventory and Place on ground. Ground object actions, nearby scroll controls and server authority remain unchanged. No new folder or dependency.

Validation: HEMTT exited zero, compiled 286 SQFs and built 11 PBOs. Git whitespace checks pass. Actual ACE menu appearance, stop/start switching, packing and respawn require in-game validation (MP-209). Prior unrelated changes preserved. Nothing installed, committed, pushed or published.


## 0.1.0.147: Multiplayer test corrections (2026-12-10)

Implemented within existing tablet, phone and beacon ownership:
- Support map picking owns the toolbar while active, surviving drawing-state refreshes. Confirm & return computes grid data and returns to the form; Back to request remains available. Double-click now confirms instead of silently sending a simple CAS request.
- Simple artillery omits detailed fields and does not require a target description; detailed mode retains its validation. Replaced the corrupted request-list separator with plain text.
- Support is no longer a universal app. Request duties, providers and server-authorized expanded access grant it. Split-mode RTOs retain access to choose a specialty. Infantry Squad Leaders cannot grant engineer duties, including via forged organization requests; old grants from those leaders no longer qualify.
- Selecting a different type for an already applied Armor crew updates the server using its applied membership. Unapplied roster changes still require Apply assignments. Type changes clear the previous crew engineer flag and incompatible mechanized links. Reassign Engineer / Recovery deliberately when needed. A new crew still needs its initial Apply. Server provider filtering remains based on applied Artillery membership, current login, side, life and tablet possession.
- Attached crews without a known vehicle fall back to one commander marker. Known vehicles remain tracked on dismount. Engineer crews use that same single representative instead of individual dismounted crew dots. Attachments never grant engineer duty. The precise original engineer-flag activation was not reproduced from screenshots; permissions, stale-duty handling and aggregation were corrected and must be retested.
- All Units includes a leader representative for same-side player groups without a logged-in tablet leadership role. Normal limited visibility remains unchanged. Static Headquarters pins are labeled '(map marker)' to distinguish them from live leader tracks. The reported stationary caption matches a catalog pin; existing user pins were not removed.
- Phone server refreshes native partner authorization every half-second, instead of only when the partner changes. Native relay expires authorization after two seconds, explaining voice loss despite an active call. Client voice tick already runs outside the phone UI; no dialog dependency added. Hangup still revokes immediately and jamming rules remain unchanged.
- Personal beacon reduced-detail resolutions moved from 2/3 to 10/25; full mesh remains resolution 1. Re-exported both variants from unchanged user sources. The exporter had treated a low per-vertex mass warning on the small 180 g hull as fatal and skipped Geometry. It now permits that warning while retaining validation of actual errors, and asserts all nine LODs exist in each output. No model enlargement or texture changes.

Validation: 8375 tablet checks, 51 support policy checks, 33 phone checks (including production heartbeat-block refresh/revocation), and Support, Organization, Armor, All Units, Phone, Drawings, Orders and Commander Chromium suites passed. New browser regressions cover toolbar refresh, simple artillery, Support icon permissions and immediate applied crew-type changes. Inspected BFT picker screenshot at its short header height. Blender validates/exports all nine LODs for both variants. HEMTT built 286 SQFs and 11 PBOs; packaging result follows. Git whitespace checks passed.

Limitations: no dedicated-server players available for reproduction or acceptance. Phone conversations with UI closed, provider refresh after role/type changes, false engineer markers, commander positions and actual Arma LOD transition distance remain runtime tests. Local client RPT contained no matching script-error evidence; the screenshots do not establish every cause. The user has now requested the detailed six-player branch testing checklist; see the documentation update below. Nothing installed, committed, pushed or published; prior unrelated changes preserved.

Package verification: Fieldlink-0.1.0.147.zip contains 16 checksum-verified files. HEMTT exited zero. No installed or Workshop copy was changed.


## Six-player branch acceptance checklist (2026-12-10, documentation only)

Added [Six-Player-Test-Checklist.md](Six-Player-Test-Checklist.md): fixed tester letters A-F, role rotations for Infantry, Armor, Air and Battlefield Commander, shared phone/beacon regressions, lifecycle/isolation cases, numbered actions and per-observer expected results. Includes session settings, result/evidence records and a reusable defect report. Recent reported failures are prioritized. Corrected stale simple-CAS, engineer-permission and All Units expectations in the master tracker and detailed QA.

No runtime tests were executed or marked passed. Larger-server and full mod-matrix coverage remain pending. Documentation links, case IDs and formatting checked; no build or version bump required. Nothing committed, pushed or published.


## 0.1.0.148: BBB portable speaker playback (2026-12-10)

Implemented the approved local-MP3 speaker scope. New ownership: `addons/speaker/functions` contains gameplay, shared scroll/UI actions, server authority, policy, AI bridge and settings; `addons/speaker/native` contains original MP3 source/codec/DSP and native test helpers. The existing voice extension imports these through explicit music commands and authenticated packet type 11. No reference code copied, new external service or streaming-site integration.

- BBB Portable Speaker names for all seven variants. Local folder setting under Fieldlink Client and Server / BBB Speakers; left playlist, right controls; Normal / Portable Speaker / Bass Boost / Voice Boost / Treble Boost. Source path stays local; nearby users share playlist controls or explicitly supply their own library.
- Worker-thread Windows Media Foundation MP3 decoding, 48 kHz mono IMA ADPCM stream, independent output queue. Authenticated server grants own source/position/volume/EQ. One outgoing stream per client, eight server streams, range-filtered listeners. Voice capture serviced first; this is not a network QoS guarantee.
- 100 m maximum open-air range with proximity obstruction and cabin effects. 150 m human-only automatic pause/resume retains the next unplayed frame; manual Pause/Off remains respected. Source disconnection revokes the grant; no automatic reconnect resurrection. Shared UI close does not stop playback.
- Ground/belt/generic vehicle-roof attachment and attached-object scroll controls. AI hears actual non-silent music through obstruction checks and investigates speaker position, without revealing a distant source.
- Added production policy checks and native source/codec/EQ/relay tests. Added master MP-210 through MP-217 and six-player SIX-60 through SIX-64, all pending runtime. Updated Portable-Speaker documentation.

Validation: MP3 decoding from existing local media, codec fidelity, all five EQ outputs, source pause/resume/stop, authenticated relay ownership/trusted metadata, distant source, range, AI activity and revocation checks passed without microphone or audible playback. Existing native voice/radio/phone/relay regression suite passed. Ten production SQF policy checks passed. HEMTT build passed 294 SQFs and 11 PBOs, with existing advisories. Packaging verified separately below.

Limitations: dedicated clients have not tested actual music quality/synchronization, several streams with live voice, JIP, ordinary source respawn, precise wall/cabin behavior, AI investigation, native UI or mount clipping. Source disconnection has a bounded buffered audio tail. Generic roof mounting may need per-vehicle offsets. No inventory item, phone pairing, stream URLs, YouTube or Spotify. No model artwork edit, so the old physical logo remains. Existing classnames retain model identity and mission references. Library scan is nonrecursive and bounded, and rescans on folder changes/restart. Windows-only native dependency is unchanged. Prior work preserved; no installation, commit, push or publish.

Package verification: Fieldlink-0.1.0.148.zip contains 16 checksum-verified files. Speaker PBO version/prefix/checksum verified; native DLL in the build matches the staged DLL. Docs link/ID and Git whitespace checks pass. Nothing installed or published.


## 0.1.0.149: Speaker folder playlists (2026-12-10)

Immediate subfolders now appear as named playlists; loose MP3s remain under Main folder. Native scan sorts folders/tracks, excludes empty/deeper/reparse directories and bounds output to 32 playlists, 128 tracks per playlist and metadata response limits. Per-playlist track rows map to distinct native file indices, including duplicate filenames in different folders. Browsing is separate from active playback. The selected playlist name, labels and index map travel with the speaker's shared state; local paths stay private. Existing next/previous/EOF actions stay inside that selected playlist. UI includes a playlist dropdown above tracks. No new addon folders or unrelated behavior changes.

Validation: native folder fixture checks pass for naming/order, root files, duplicate filenames, empty/nested exclusion, invalid playlist indices and actual subfolder MP3 decoding; existing music source/codec/EQ/relay checks pass. Ten production policy checks pass. HEMTT and archive verification recorded below. Added multiplayer acceptance MP-218 / SIX-65; actual in-game dropdown/shared control behavior remains pending. No commit/push/install/publication.

Verification: HEMTT exited zero, 294 SQFs / 11 PBOs. Fieldlink-0.1.0.149.zip contains 16 checksum-verified files; built native DLL matches staged DLL. Git whitespace check passed.

## 2026-12-11 | BBB inventory speakers and vehicle music radios | 0.1.0.150

- Fixed undefined scroll-action target parameters when opening ground/vehicle-attached speakers.
- Added seven color inventory items, ground/rear-belt deployment, and packing with capacity checks and server-serialized transfers.
- Added built-in music radios to land vehicles, aircraft and boats, sharing local playlists and controls. Default cabin-only audio; Play outside enables exterior and cabin audio together. Physical mount/pack actions are excluded from built-in radios.
- Native authenticated relay enforces occupant/exterior routing and range. Portable-speaker behavior remains intact; exterior AI hearing follows the outside toggle.
- Validation: native voice regression suite, MP3/playlist/music suite including vehicle routing checks, and ten production SQF policy checks passed. HEMTT build passed (294 SQF files, 11 PBOs); existing lint warnings remain. In-game/dedicated/JIP inventory, mounting and sound checks remain pending. Inventory thumbnails currently use Arma's radio icon.
- No commit, push, install or publication.

Ownership: `addons/speaker` owns inventory/config/UI/deployment and vehicle emitter state; `addons/voice/native/fieldlink.cc` extends the existing music grant and listener routing. Update both DLL and PBOs together. No new folders or external dependencies beyond the used CBA miscellaneous-item addon.

## 2026-12-11 | Speaker CBA dependency fix | 0.1.0.151

Replaced invalid cba_misc dependency with cba_common, verified against upstream CBA addons/common/CfgWeapons.hpp. Fixes build 150 startup dependency error. Arma startup and inventory deployment retest pending. No commit, push or publication.

Validation: HEMTT exited zero, 294 SQF files and 11 PBOs; build 151 archive checksum verification passed for all 16 files. Existing lint warnings remain. Runtime startup retest pending.

## 2026-12-11 | Personal beacon ACE Arsenal restore | 0.1.0.152

Added baseWeapon links on green and grey beacon inventory classes, inherited by their hidden side-bound variants. ACE verifyLoadout resolves these through baseWeapon to the available public item instead of discarding them. Existing saved loadouts can recover without resaving when the public beacon is available in that Arsenal. Arsenal restores a fresh item bound to the current side; captured physical beacons keep their original side. Verified against upstream ACE arsenal fnc_verifyLoadout.sqf and fnc_baseWeapon.sqf. Runtime ACE loadout retest pending; no commit, push or publication.

Build 152 validation: HEMTT exited zero (294 SQFs, 11 PBOs); archive verification passed for all 16 files. Git diff whitespace check passed. ACE in-game restore remains pending.

## 2026-12-11 | Speaker dialog and ACE Equipment controls | 0.1.0.153

Speaker onLoad now passes its actual display into UI initialization instead of relying on findDisplay during creation; UI disables serialization and opens next frame after interaction callbacks. Added optional ACE Equipment > BBB Speaker menu for inventory ground/rear-belt deployment, belt music controls/pause/off/ground/pack, and occupied-vehicle music controls. Added deployed-speaker ACE interaction; retained deployed scroll controls and non-ACE inventory/self fallbacks. New function stays in existing addons/speaker/functions; no hard ACE dependency. Runtime menu/dialog tests pending. No commit, push or publication.

Build 153 verification: HEMTT exited zero, 295 SQFs / 11 PBOs; package checksum verification passed for 16 files. Whitespace diff check passed. Runtime ACE/UI checks remain pending.

## 2026-12-11 | HTML speaker player and Play routing | 0.1.0.154

Replaced native control UI with speaker-owned player.html and browser bridge. Standard olive/dark Fieldlink theme for everyone; existing reserved personal account gets pink/lavender and trans pride flag. Cosmetic only, identical permissions and playback. Play selected submits the selected local track/playlist or shared track; Resume remains separate. Previously Play/resume on an unstarted speaker silently did nothing. Added empty-library and voice-disconnection feedback. ACE and scroll entry points preserved. No new folders, external web content, or new native protocol. Chromium bridge/theme/safe-label/empty-library tests and ten production playback-policy checks passed. Arma audio and HTML runtime retest pending. No commit/push/publication.

Build 154: HEMTT exited zero (295 SQF files, 11 PBOs), 16-file archive checksum verification passed. Standard/personal screenshots visually checked after correcting text encoding. Runtime audio remains pending.

## 2026-12-11 | Speaker silent-playback diagnostics | 0.1.0.155

Music output initialization errors are now exposed instead of silently swallowed. Failed music-output initialization retries every five seconds; no microphone changes. UI shows output readiness and cumulative sent/received/mixed frames to distinguish stream request state from audio delivery. Speaker audio bypasses jammers and uses the Fieldlink output device, not Arma music/effects sliders. Real client MP3-to-relay-to-self-listener test passes; actual user-reported silence is not yet reproduced or confirmed fixed. UI previews generated with sample songs for both themes. No commit, push or publication.

Build 155 validation: full native voice regression suite passed; music/playlist/routing/self-listener and missing-device diagnostics passed; browser checks passed; HEMTT (295 SQFs/11 PBOs) and 16-file archive verification passed. In-game silent-playback cause still unresolved, retest with counters required.

## 2026-12-11 | Music buffer starvation and voice isolation | 0.1.0.156

Corrected music output refill threshold to follow actual Windows buffer capacity plus headroom, preventing repeated silent top-ups from starving music mixing. Split music/voice recording sequence counters so music cannot create gaps in voice diagnostic recordings. Music mixing follows voice mixing; music render exceptions close/retry only music output instead of terminating the shared voice worker. Runtime logs still show radio PTT transitions reaching the native bridge. User report includes proximity stutter, silent music and radio cues failing; whole symptom set not yet confirmed fixed in Arma.

New native checks exercise independent recording slots and actual silent WASAPI output with concurrent proximity/radio transport. No microphone captured, no audible test music. These pass. Full voice regression and package validation follow. Arma left open and loaded DLL unchanged during diagnosis.

Build 156 verification: full native voice regression and new silent WASAPI/concurrent music-voice-radio tests passed. HEMTT exited zero (295 SQFs, 11 PBOs), 16-file archive checks passed, staged/packed DLL hashes match. Arma was closed by user before rebuilding. In-game acceptance remains pending.

## 2026-12-11 | Separate music and voice workers and transport | 0.1.0.157

Music now owns its client worker, server relay instance/worker, UDP socket, independent session key, replay/sequence state, decoder, playback buffers and WASAPI output lifecycle. Voice no longer decodes, queues or renders music. The common DLL, packet helpers, player identity/session provisioning and output-device preference remain shared; processing and transport are separate. Speaker geometry updates use a dedicated music interface. Music connection/device failures are shown independently in the player UI.

Music uses voice UDP port + 1 (default voice 9988, music 9989); voice 65535 uses music 65534. Servers must open/forward both UDP ports. Update the DLL and PBOs together and restart Arma/server. Music still bypasses radio jammers. No YouTube/Spotify functionality or reference code imported; LiveRadio and YT Radio were read-only architectural references.

Validation: full native voice regression, MP3/playlists/range/cabin routing, independent music/voice concurrent transport, actual silent WASAPI music rendering, cross-port packet filtering, missing music output diagnostics, and voice survival after music relay shutdown passed. Ten production SQF playback policy checks and HTML browser checks passed. No microphone captured or audible music used in native tests. In-game audible playback, PTT/proximity stability, phones, reconnect/JIP and dedicated port configuration remain pending. No commit, push or publication.

Build 157 verification: HEMTT exited zero (296 SQF files, 11 PBOs), existing lint warnings remain. Archive verification passed for all 16 files; staged and packed DLL hashes match. No Arma game process was running during replacement. In-game and dedicated-server acceptance remain pending.

## 2026-12-11 | Speaker volume and vehicle music range | 0.1.0.158

Added a direct speaker-volume slider and visible open-air range readout to both HTML themes. Existing per-emitter volume already scaled PCM loudness and propagation; new regression checks establish 50 percent amplitude and zero-volume silence. No song normalization or global music gain was added. User confirmed build 157 music works locally; dedicated-server acceptance is still pending.

Built-in vehicle radios now use up to 200 m exterior range at full volume, 100 m at half volume, with cabin-only behavior preserved until Play outside is enabled. Portable ground/belt/vehicle-mounted BBB speakers remain 100 m maximum. Relay range filtering, listener validation, UI range and AI hearing agree. Vehicle activity radius is 250 m so 150-to-200 m listeners do not trigger auto-pause; portable activity radius remains 150 m. Only players keep streams active. Walls, terrain and vehicle obstruction still reduce sound.

Validation: native music suite passed, including PCM gain/mute, vehicle full/half/muted routing, concurrent voice transport and isolated failures. Thirteen production SQF playback-policy checks and HTML volume-slider/range/theme controls passed. Native DLL built in work/native without replacing the running Arma package. Packaging and in-game loudness/distance/AI testing pending. No commit, push or publication.

### Personal beacon stale scroll actions (included in pending build 158)

Packing deletes the deployed object; its cached client reference then becomes objNull. The nearby-menu change detector previously considered that equal to no beacon and retained player-owned scroll actions. Cleanup now explicitly removes existing action IDs when no beacon remains. Ground actions also check current beacon existence, life, visibility, attachment, distance and placement lock before appearing. ACE inventory/belt controls and deployed scroll interactions remain. User is still testing build 157; do not replace the running package. Packaging and in-game pickup/attach/destroy/nearby-player cleanup checks pending. No commit or publication.

Validation: HEMTT check exited zero (296 SQF files, 15 configs); existing lint warnings remain. No build/package replacement performed while Arma remains open. Runtime action removal still requires retest.

### Server music stutter investigation and jitter fix (pending build 158)

User reports build 157 speakers and built-in vehicle music stutter on a dedicated server; clarified that handheld voice radios are not implicated. Screenshot shows Output ready, Sent 1024, Received 796, Mixed 796. Those counters alone do not establish packet loss or prove a particular cause.

Found relay music logic dropping every packet received less than 14 ms after the preceding accepted packet. Replaced this spacing check with a 50-frame/second token bucket allowing bursts of ten frames, retaining authentication, replay rejection and per-peer rate bounds. Network batching can now deliver consecutive valid frames without deliberate drops. Music playback primes six frames (120 ms) and returns to priming after starvation. Added cumulative Rebuffers and Device gaps to music diagnostics/UI, leaving voice processing unchanged.

Validation: native music regression including a new six-packet WAN-burst test passed, plus actual silent WASAPI/concurrent voice transport and independent failure checks. Native DLL compiled only to work/native. HEMTT check exited zero (296 SQF files, 15 configs); existing warnings remain. Actual dedicated-server stutter resolution and subjective latency remain unverified. Keep installed build unchanged until user closes Arma, then stage matching DLL/PBOs on clients and server. No commit, push or publication.

### Build 158 packaged, 2026-12-11

User closed Arma and authorized packaging all pending fixes. Confirmed no Arma client/dedicated process running, staged validated native DLL, and ran HEMTT build successfully: 296 SQFs, 11 PBOs, existing lint warnings remain. Package-Build verified all 16 files in .hemttout/Fieldlink-0.1.0.158.zip; work/native and packed DLL SHA-256 hashes match. Includes speaker volume/range UI, 200 m vehicle exterior audio, beacon scroll cleanup and music burst/rebuffering changes. Update clients and server together, then restart. Dedicated-server audio smoothness and beacon cleanup still require runtime acceptance. No commit, push or publication.

## 2026-12-11 | Build warning cleanup | 0.1.0.159

Reworked reported SQF constant branches, boolean-to-number conversions, empty-array comparisons, vehicle checks, config lookups, typed intel payload validation and last-element access. Last-element reads use param with the existing positive index to remain compatible with the SQF-VM test runtime. Op Board phase index generation now uses an explicit forEach loop rather than a flagged apply loop variable. Unrelated pending edits preserved; no native audio changes.

Two verified false positives are handled narrowly: Eden defaultValue remains a string expression, with that property excluded from the quoted-math lint; PageLoaded/JSDialog remain unchanged valid browser events, passed as named local values at the six registration sites. HEMTT 1.24 source revealed its event ignore setting compares the command name instead of event name, so no broad event-check suppression was added.

Sources: https://community.bistudio.com/wiki/CT_WEBBROWSER ; https://community.bistudio.com/wiki/Eden_Editor:_Configuring_Attributes ; https://hemtt.dev/lints/config.html#math_could_be_unquoted ; https://github.com/BrettMayson/HEMTT/blob/v1.24.0/libs/sqf/src/analyze/lints/s02_event_handlers.rs .

Validation: HEMTT check exited zero without warning/help/error diagnostics. Existing tests passed: 8,375 tablet cases, 51 support, 46 commander, 18 armor, 138 organization, 61 medical; phone/speaker/tablet/drawing browser checks passed. Packaging verification follows. Runtime tablet, phone, speaker, Eden attributes and dedicated multiplayer retests remain pending. No commit, push or publication.

Build 159 completed with zero warning/help/error diagnostics (296 SQFs, 11 PBOs). Archive verified all 16 files at .hemttout/Fieldlink-0.1.0.159.zip. Native DLL unchanged from validated build 158. Runtime acceptance remains pending; no commit/push/publication.

## 2026-12-11 | Quieter low speaker volume | 0.1.0.160 (pending package)

User confirms music now transmits smoothly on the server, but 10 percent is too loud for conversation. Changed only music's per-emitter PCM gain from linear to squared slider level. Ten percent control now yields 1 percent of full-scale amplitude instead of 10 percent (20 dB below its previous level); 50 percent yields 25 percent instead of 50 percent. Full volume, voice processing, source recordings, EQ choices and server-authoritative range/AI settings are unchanged. This affects both portable BBB speakers and built-in vehicle music radios.

Validation: native music suite passed, including actual mixed-sample amplitude at 10/50 percent for all five EQs, mute and monotonic levels, WAN bursts, range/cabin routing, silent WASAPI/concurrent voice and isolated music failure checks. DLL compiled to work/native only; Arma remains open and installed package unchanged. Listening acceptance for conversation balance and packaging remain pending. No commit, push or publication.

Build 160 packaged after user closed Arma. HEMTT build exited zero without warning/help/error diagnostics (296 SQFs, 11 PBOs). Archive verified all 16 files; validated work/native and packed DLL SHA-256 hashes match. Package: .hemttout/Fieldlink-0.1.0.160.zip. Listening acceptance remains pending; no commit, push or publication.


## 2026-12-11 | Vehicle music leakage and open vehicles | 0.1.0.161

Enclosed vehicle music now leaks outside with cabin attenuation and low-pass muffling while Play outside is OFF. Occupants retain clear music; exterior loudspeaker mode removes the source cabin muffling. The existing squared volume gain and volume-dependent 200 m maximum vehicle range remain. Armor and enclosed aircraft have stronger leakage attenuation. Music stopped, paused or muted remains silent.

Open vehicles force Play outside ON in server controls and native grants. The HTML button is disabled and labeled for open vehicles. Classification reuses voice vehicle profiles, including configured overrides, open cars, quadbikes, LSVs and open aircraft; an optional vehicle argument resolves empty vehicles without changing existing voice callers. Portable speakers are unchanged. AI can respond to reduced-range cabin leakage.

Validation: native MP3/relay tests cover enclosed leakage, armor/aircraft loss, forced open classes, clear occupants, exterior mode, volume/range/mute, WAN bursts and concurrent isolated voice transport. HTML disabled-toggle and muffled-label checks, 13 SQF policy checks and HEMTT check pass. HEMTT build 161 passed with zero warning/help/error diagnostics, 296 SQFs and 11 PBOs. Package-Build verified all 16 archive files; native and packed DLL hashes match. Modded vehicle classification, subjective muffling, AI responses and dedicated multiplayer remain pending (MP-232). No commit, push or publication.


## 2026-12-11 | Stronger cabin music muffling | 0.1.0.162

User found build 161 exterior cabin leakage too clear. Music cabin filtering now uses two low-pass stages at 350 Hz for ordinary cabins, approximately 175 Hz for armor and 117 Hz for enclosed aircraft. Cabin amplitude factor is now 0.25 per loss unit instead of 0.65. Clear occupant playback and open/exterior-speaker paths (zero cabin loss) retain their existing processing. Voice, range limits and AI policy are unchanged. This also strengthens music filtering where an existing cabin boundary applies to a portable speaker.

Validation: native music suite passes, including new steady-state 100 Hz/2 kHz energy tests proving strong treble suppression and lower leakage gain, existing clear EQ/volume, routing, WAN burst and concurrent voice checks. HEMTT check passes without warnings. DLL compiled with NoStage; Arma remains open, so installed DLL and build 161 package remain unchanged. In-game listening and dedicated tests pending under MP-232. No commit, push or publication.


## 2026-12-11 | Personal music controls and cabin openings | 0.1.0.162

Extended the same unshipped build 162 with client-only Hear music and Personal music volume under Configure Addons > Fieldlink Client and Server > BBB Speakers. Each player can independently reduce or mute each source in the HTML player. Shared volume retains physical range and affects everyone; personal gain only attenuates local rendered music, including own sources and clear cabin playback, without changing voice, AI or source playback. Master settings persist through CBA; per-object choices last for this mission/client session and are reapplied across music reconnects. No amplification above the shared source is allowed.

Added Music: personal listening controls on the player's scroll menu, opening the nearest playing source within 200 m. The UI lists nearby sources and permits local changes out to 200 m; shared controls remain disabled beyond 5 m unless inside that vehicle, with existing server validation. Mute preserves the personal volume for unmute. This also covers ACE users through the personal scroll action and the existing ACE speaker player UI.

Built-in enclosed radios now sample recognizable door/window animation names, AnimationSources and destroyed door/glass/window hitpoints. Partial openings reduce cabin loss continuously; a fully open/missing door removes source cabin loss, window openings/destroyed glass reduce it by up to 65 percent. Closed states restore build 162's stronger muffling. Chassis-open vehicles still force exterior playback and disable its toggle. AI leakage applies the opening factor too. This does not change voice occlusion. Naming heuristics cannot guarantee every modded panel; engine/gear/weapon bay/handle/destruct animations are excluded. Explicit config mappings and object override are supported, documented in Portable-Speaker.md.

Validation: 13 playback and 14 opening-policy SQF-VM checks pass; HTML personal mute/volume/source selection, remote shared-control disabling and global mute status pass; HEMTT check compiles 298 SQFs with zero warnings. Native tests include opening/closing relay metadata, per-listener gain/mute bounds, spectral muffling and existing transport/voice regression. Native completion and packaging status recorded below. Arma remains running; installed files unchanged. Dedicated/JIP/ACE actions, actual vehicle panels and two-listener isolation require MP-234/235. No commit, push or publication.

Native music suite completed successfully, including local volume command bounds, master/per-source attenuation, opening/closing relay loss, MP3 decoding, WAN bursts, silent WASAPI and concurrent voice transport. Updated DLL compiled to work/native with NoStage. Final HEMTT check and diff whitespace check passed. Arma remains open; packaging awaits closure.

Build 162 packaged after user closed Arma. HEMTT build passed with zero warning/help/error diagnostics: 298 SQFs and 11 PBOs. Package-Build verified all 16 archive files in .hemttout/Fieldlink-0.1.0.162.zip; validated native and packed DLL SHA-256 hashes match. Pending in-game listening, modded vehicle panel compatibility and multiplayer isolation tests remain MP-233/234/235. No commit, push or publication.

User explicitly authorized hemtt publish. It completed with exit code 0 and confirmed Steam Workshop item 3854082067 updated to 0.1.0.162 on 2026-12-11. Build completed without warnings (298 SQFs, 11 PBOs); release archives created in releases/. Workshop description, title, visibility, tags and previews unchanged; changelog is Version 0.1.0.162. No Git commit or push. Runtime checks MP-233/234/235 remain pending.


## 2026-12-11 | Stabilize music stereo positioning | 0.1.0.163 (awaiting packaging)

User reports rapid left/right bouncing from speakers and vehicle radios. Found cabin music used delayed server listener coordinates for panning against newer local coordinates. Clear cabin music now anchors to the current local listener, keeping equal left/right gains and avoiding movement-dependent cabin attenuation. Music panning blends toward center within two horizontal meters, smooths directional changes over successive blocks and retains the last valid horizontal heading while looking vertically. Changes are confined to MusicFilter; voice gains, personal volume, muffling and network delivery remain intact.

Native tests pass for moving cabin coordinate mismatch, alternating near-listener position jitter, stable stationary source direction, preserved distant directionality and vertical-heading stability, alongside the full existing music suite. HEMTT check passed without warnings (298 SQFs). This fixes demonstrated code paths, not yet a confirmed reproduction of every reported in-game speaker case. User clarification about stationary ground speakers was requested. In-game and dedicated stereo acceptance remain pending MP-236. Arma is running; NoStage validation leaves installed and Workshop build 162 unchanged. No commit, push or publication.


## 2026-12-11 | Music player, playlists and vehicle handoff | 0.1.0.163

Implemented the approved music update alongside the pending stereo stability fix. Speaker code remains in addons/speaker; the existing shared native entry point exposes its music commands. References and unrelated systems are unchanged.

Added My Music (one entry per byte-identical MP3 across scanned folders), folder Playlists, a loop toggle, shuffle order, elapsed/duration timeline and controller-only seek. Create Playlist makes a childfolder beneath the configured music directory; Add Selected Song copies the original without moving or overwriting it. Equal filename/different content receives a hash suffix. Empty childfolders appear; deeper nesting is not scanned. Scanning is limited to 32 lists and 4096 files, with 64-row UI pages. Different encodings or tags are different files even if they represent the same song. File indices remain stable through playlist rescans. Paths remain client-local.

The HTML player now has Music and Settings pages, combined pause/resume, 0-100 sliders in single-unit steps, EQ and per-listener mute/volume on the main page. Removed diagnostics, master-setting readout, range/footer reminders and redundant volume buttons. Master preferences remain in Configure Addons. Ground speakers show Attach to Rear Belt and Pack Away; belt speakers use existing self-interactions. Removed portable-to-vehicle attachment actions, using built-in radios instead. Added mouse-wheel forwarding and browser scrolling support. Both personal and standard themes remain.

Server control ownership: belt wearer controls their speaker, ground speaker UI holds a renewable four-second lease, and others retain personal listening controls. One eligible human occupant controls a vehicle from any seat. With multiple occupants, the driver controls it or explicitly passes the aux; a new driver invalidates the old delegation. Physical actions can acquire an unheld portable lease. Shared controls validate the caller on the server.

Playing belt music transfers to an empty vehicle radio on driver entry and returns on exit with current track/settings. Passenger entry pauses the belt; exit resumes unless manually stopped/paused. Existing vehicle music is preserved until Use Belt Music is selected. Stopping existing vehicle music does not silently trigger takeover. Decoder retargeting preserves the cursor. Manually stopping transferred radio music does not restart it on exit. Enclosed exterior mode OFF now has a 50 m maximum range scaled by shared volume; exterior/open vehicles retain 200 m. Strong cabin muffling remains. Destroyed/deleted vehicle recovery, death/respawn, latency and actual seat transitions still require runtime testing.

Validation: native MP3/music suite and DLL compilation passed, including duplicate scanning, folder creation/copy validation, seek/retarget, range boundaries, stereo stability, WAN burst handling and concurrent isolated voice. Browser checks passed for both themes, layout, wheel scrolling, playback, seek, shuffle/loop, playlist editing, aux and personal controls. SQF-VM passed 56 policy/ownership/seat/order checks. HEMTT check compiled 303 SQFs without warnings. These checks do not establish Arma or dedicated-server acceptance. See MP-237 through MP-240. Package validation is recorded below. No commit, push or Workshop publish.

Build 163 completed after confirming the Arma game was closed (launcher only). HEMTT build passed without warning/help/error diagnostics: 303 SQFs and 11 PBOs. Package-Build checksum-verified all 16 files in `.hemttout/Fieldlink-0.1.0.163.zip`. Native, staged and packed DLL SHA-256 hashes match. Runtime acceptance remains pending MP-237 through MP-240. Workshop remains build 162; no commit, push or publication.

2026-12-11 checkpoint: user authorized the broad commit/push. Commit 79ad5de captures 103 source/asset files for build 163 and was pushed to origin/Dev. Ignored docs, tools, references, DLLs and packages remain local. No Workshop publish; runtime acceptance remains pending.


## 2026-12-11 | Playlist management, retained radios and personal themes | 0.1.0.164

Added Create New Playlist above the playlist selector with a naming dialog. Add Currently Playing to Playlist copies the active local source song into the selected folder; browsing a different song no longer determines what gets copied. Other players' source files cannot be copied from their computers. Delete Playlist requires a confirmation and preserves verified copies of every MP3 in the main folder before removing any playlist files. Equal content reuses a destination; different content with the same filename receives a hash suffix. Non-MP3 files, subfolders and links prevent deletion and require manual management. No recursive removal. Filesystem failures retain preserved copies and report errors; retry if Windows locks an active song. MP3 remains the only supported format. Existing music directories were not modified during development; tests use isolated fixture copies.

Vehicle Play Outside and Pass the Aux moved below Sound Preset on Music. Deliberate shared playback, volume, EQ, exterior or explicit belt-switch changes retain transferred music in the vehicle on exit. Opening the UI, browsing, theme changes and personal listening controls do not. Starting a new personal source still replaces the player's old vehicle stream under the existing one-source-per-client rule.

Added matching original vector cherry-blossom decoration, soft pink/purple controls and trans flag to the account-specific speaker and tablet themes. Everyone else's interface remains standard. Use Default Theme is available only to the designated account in each Settings page. One client profile preference applies to both apps and is saved immediately, independent of tablet role/preferences. Default mode removes personal colors, flowers, flag and personal player subtitle before the initial rendered state. Tablet BFT/camera transparency and operational status colors remain; the physical tablet model is unchanged.

Ownership remains addons/speaker for music/playlist/native behavior and addons/tablet for tablet presentation. No new folders, third-party artwork, new runtime dependency or settings category. BUILD incremented once to 164. Checkpoint commit 79ad5de remains unchanged; this change set is not committed or pushed.

User runtime evidence for build 163: reliable mouse-wheel scrolling; ground/belt UI controls accepted; driver transfer, passenger pause, lone-occupant control and resume on exit worked locally. This does not establish multiplayer aux, concurrent control, JIP, stereo acceptance or new build 164 behavior.

Validation: native tests cover current-song ownership, deletion preservation, empty folders, filename collisions, nested-content/path refusal and existing decoding, seek, transport, stereo and voice separation. Browser tests cover dialogs, confirmation/cancel, controls on Music, both themes, account eligibility, default-mode decoration removal and transparent map/camera surfaces. Production SQF simulation covers 18 seat/retention/order cases plus 41 policy/ownership cases. HEMTT and packaging results follow. Actual profile persistence after Arma restart, native browser visuals, deletion with active files and dedicated behavior remain runtime checks MP-241/242.

Build 164 packaging completed with Arma closed (launcher only). HEMTT build passed with no warning/help/error diagnostics, 303 SQFs and 11 PBOs. Package-Build verified all 16 archive files in `.hemttout/Fieldlink-0.1.0.164.zip`; native/staged/packed DLL hashes match. Native music suite, speaker/tablet browser checks, theme previews, and 59 scripted behavior checks passed. Actual engine visuals, restart persistence, active-file deletion and multiplayer behavior remain pending MP-241/242. Nothing committed, pushed or published; Workshop remains build 162.


## 2026-12-11 | Full-screen blossom accents and playlist destination | 0.1.0.165

Expanded the account-specific music and tablet themes with original vector blossom clusters and scattered petals across the background. Translucent music panels retain readable controls. Artwork is noninteractive, disappears in default mode, and is excluded from tablet BFT, footer, camera and marker overlays.

Added Destination Playlist next to Add Currently Playing to Playlist. Its selection is independent of the browsing playlist, survives state refreshes while valid, and is available in both My Music and Playlists. Main folder is excluded; no destination disables copying. Existing local-source ownership and native copy validation remain unchanged.

Validation: speaker browser and personal-theme tests pass, including choosing a different destination, retaining it across browsing changes and confirming the emitted copy destination. Inspected music/tablet previews. HEMTT check passed 303 SQFs without warnings. Runtime UI checks remain pending. Native code unchanged from validated build 164. No commit, push or Workshop publish.

Build 165: HEMTT build passed without warnings (303 SQFs, 11 PBOs), and Package-Build checksum-verified all 16 files in `.hemttout/Fieldlink-0.1.0.165.zip`. Tablet navigation/settings/marker/scaled hitbox browser regression also passed. Arma game was closed. Runtime check MP-243 remains pending. No commit, push or publication.


## 2026-12-11 | Installed personal font | 0.1.0.166

Personal speaker/tablet themes now use CSS local() lookup for the installed Follow You Into the World font (full and PostScript names). No TTF, WOFF, embedded font data or remote font request is included. Arial/sans-serif is the fallback if Windows or Arma's browser cannot expose the font. Default Theme and all other accounts retain the standard font. The user confirmed embedding permission but explicitly selected local-only use.

Verified the existing per-user Windows font registration. Browser tests load the real installed font and verify personal/default CSS switching for both apps. Existing source font file was not modified or installed by this task. Native code unchanged. Restart Arma after installing fonts if needed; actual engine font discovery and legibility require MP-244. No commit, push or Workshop publish. Build/package evidence follows.

Build 166 completed: HEMTT build passed without warnings, 303 SQFs and 11 PBOs. Package-Build checksum-verified all 16 archive files. Confirmed both CSS font sources use local() only and no font binaries exist in addon source. Installed-font/theme browser checks and speaker/tablet regressions passed. Arma game was closed during packaging. In-game font lookup remains pending MP-244. No commit, push or Workshop publish.
