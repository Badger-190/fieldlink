# Fieldlink multiplayer test: December 18, 2026

**Checkpoint:** 0.1.0.236, Workshop item 3854082067. **Team:** three players on a dedicated server. All boxes start untested. This run sheet takes precedence over older build-specific instructions in the historical checklists.

## Session record

| Field | Record |
| --- | --- |
| Server / mission / terrain | |
| Server build and each client's loaded build | |
| Mod preset and ACE version | |
| A / B / C names | |
| Start time / timezone | |
| Propagation / jamming / EMP modes | |
| Recording names and RPT locations | |

Use **Pass / Fail / Blocked / Not tested** in the result log below. Tick a box only after its expected behavior passes. Record partial coverage instead of ticking an entire case. A local build or old single-player result is not a multiplayer pass.

## Roles and order

- **A: test lead, Zeus and Battlefield Commander.** Operates devices, records settings and logs results. Close Zeus for ordinary listening tests so camera hearing does not change the result.
- **B: radio operator, crew/driver and engineer.** Carries SR and LR; operates the placed-radio handset and repairs EMP targets.
- **C: listener, passenger/infantry and reconnect tester.** Carries SR and LR; later rotates through opposing side and support-provider roles.
- Rotate sender/listener roles after each major audio block. Only one Battlefield Commander is needed.

**Core pass:** setup, radios, physical sets, intercom, music, jamming/EMP, planning and reconnect. Budget roughly 2-3 hours including setup and notes; stop to capture failures, not to debug every one live. **Extended pass:** specialist apps, compatibility and larger-group cases below. If time runs short, leave them explicitly Not tested.

## Prepare the mission

- [ ] **SET-01, matching installation.** Restart/update the dedicated server and all clients to 236; verify the loaded version in RPT, not just the subscribed Workshop item. Remove duplicate local test copies from the launch preset. Server uses `fieldlink_0.1.0.236.bikey`. Expected: all connect without signature/version errors and Fieldlink voice initializes.
- [ ] **SET-02, equipment and sites.** Give everyone a tablet, SR, LR and access to spare radios, phone, signal tool, personal rescue beacon and speakers. Prepare a ground and table SR/LR handset station, APC/tank with cargo seats, helicopter, ordinary car, repair resources, a jammer, tower, booster, EMP emitter and separate protected/unprotected targets. Include an open area, building/town street and ridge/valley route. Jammers and EMPs start inactive.
- [ ] **SET-03, mission data.** Save Radio Net Plan entries before configuring fixed stations. Add an OrBat company/platoon and assigned squads/slots, a short two-phase Op Board, and AI-only friendly/enemy groups. Provide respawn and a way for C to change side/role without editing the whole mission.
- [ ] **SET-04, diagnostics and baseline.** Record idle/walking client frame time or FPS and server FPS for about one minute, then repeat with radios/placed stations active. Leave Enable RPT Debug off for the baseline. If a failure occurs, enable it on the relevant clients/server for one reproduction, collect RPTs, then disable it again. Record video/audio from sender and receiver when possible.

### Suggested common radio plan

These are test fixtures, not mandatory settings. Keep codes off initially. Each player creates their own matching channel pairs; personal programmers must not populate from Radio Net Plan.

| Radio/channel | PRI MHz | ADD MHz | Purpose |
| --- | --- | --- | --- |
| SR Squad | 111 | 111.1 | Active pair |
| SR Monitor A | 112 | 112.1 | Scan primary |
| SR Monitor B | 113 | 113.1 | Scan primary |
| LR Command | 30 | 30.1 | Active pair and placed LR |
| LR Monitor | 31 | 31.1 | Scan primary |

## 1. Personal radios and programmer

- [ ] **RAD-01, basic audio.** A sends a different short phrase on SR PRI, SR ADD, LR PRI and LR ADD while B/C listen, then rotate. Expected: correct tuned receivers hear each slot, wrong frequencies do not, voice remains intelligible and stable, mouth movement follows speaking, and ending PTT stops transmission.
- [ ] **RAD-02, personal editing and Swap.** B renames/edits a channel and adds an eleventh; A/C leave their lists unchanged. Expected: only B's plan changes; paging works; Edit alone does not retune; Swap loads that row's PRI/ADD pair and preserves volume/ears. Radio keypad entry still works and becomes MANUAL without overwriting a saved channel.
- [ ] **RAD-03, Monitor and count.** C enables three differently named channels sharing one primary frequency/code, including a row on another page. Expected: count is 3 and all three buttons show MON: ON immediately. Toggle one off: count is 2. Repeat rapidly and with distinct frequencies, and independently on LR. No refresh is required. Count covers the displayed radio family's whole list, not just this page.
- [ ] **RAD-04, scanner arbitration.** C stays on SR Squad and monitors 112/113. A talks on 112 while B talks on 113. Expected: one scanned frequency is heard at a time. B changes to C's active 111 and talks: active traffic preempts scanning. After active traffic ends and a short quiet gap, scanning resumes. ADD 112.1 alone must not be scanned. Clear every SR/LR Monitor: scanning stops without a separate Scan button.
- [ ] **RAD-05, transmit stays selected.** While C hears a scanned channel, C transmits on selected PRI, then selected ADD. Expected: the correctly tuned listener receives it; scanning never silently retunes PTT. Use next/previous and direct-channel keybinds: programmer/HUD identify the channel, show pending changes honestly and update when acknowledged. Rebind a channel key and repeat.
- [ ] **RAD-06, listening controls and codes.** B transmits SR while C transmits LR to A; repeat pairs until all four active slots are exercised. A adjusts independent PRI/ADD gain, left/right/both ears and priority. Expected: only A's listening changes; active streams are not silenced by scanning. Repeat one slot with matching four-digit code, wrong code and protection off, including a leading-zero code. Wrong protection must not yield intelligible reception.
- [ ] **RAD-07, UI transmission.** Transmit during tablet use, ACE vehicle repair and patient treatment/packing. Repeat PRI/ADD on SR/LR and a rebound PTT. Expected: radio works through these UIs, releases when the key is released or focus is lost, and cannot get stuck. ACE/vanilla Arsenal blocks PTT as designed.
- [ ] **RAD-08, save/load and loadouts.** Save radio settings with distinct personal plans and Monitor selections; change them, then Restore. Reconnect and restart Arma. Expected: plans/monitor choices survive and restore, saved snapshots are not changed by later edits, and other players' plans remain private. Save/load a kit with numbered radios and personal rescue beacon; repeat after modifying the kit outside Arsenal and in Eden. Radios/beacon return and fresh radios can still be equipped.

## 2. Placed radios and borrowed handsets

- [ ] **WR-01, authoring and sound.** Check ground/table models and Fixed radio programming saved from Radio Net Plan. B transmits carried LR at 30; A/C hear the separate placed LR speaker. Repeat SR. Expected: correct models, default pair and monitored primaries; direct ACE interaction on the radio; no silent station, duplicated audio or recurring stutters.
- [ ] **WR-02, handset priority and limits.** C picks up the placed handset, B sends on its PRI/ADD. C replies while carrying differently tuned personal radios. Expected: the station takes transmit priority, uses its own location/range and locked defaults, and cannot be reprogrammed by its user. Walk beyond 5 m or hang up: connection ends and personal-radio controls return. A second user cannot take an occupied handset.
- [ ] **WR-03, borrowed RTO handset.** B carries an LR, C borrows it, A transmits. Expected: B and C can both listen. B/C try PTT simultaneously: only one uses that physical transmitter; release allows the other to transmit. Move/transfer the radio and verify connection cleanup.
- [ ] **WR-04, dropped/dead radios.** Enable a radio speaker, drop it, then repeat with an incapacitated/dead RTO. Expected: incoming radio audio still plays at the radio; a valid handset permits a call for help where allowed. Pick up/transfer/delete the radio or corpse: tuning persists where appropriate and no orphan speaker/handset remains.

## 3. Vehicle intercom and infantry phone

- [ ] **IC-01, networks.** A/B occupy crew seats and C a passenger seat in an APC, then swap seats. Speak normally using voice activity. Expected: crew and passenger headset networks separate and follow seats. Nearby physical speech can still cross the cabin; do not mistake that for headset leakage. No normal intercom PTT is required.
- [ ] **IC-02, all-call and headset.** Hold/release combined-net PTT from crew and passenger, then rebind and repeat with UI open. Expected: both connected networks hear one copy; release stops the override. Vehicle ACE action initially says Disconnect headset, then Connect headset. Personal intercom volume does not alter radio/music/proximity. Exit/re-enter, unconsciousness and respawn clear stale all-call/headset state.
- [ ] **IC-03, infantry phone.** A uses the normal vehicle ACE interaction outside; B is crew and C passenger. Expected: phone joins crew, crew can reply, passenger headset speech is separate, and all-call reaches connected networks. One phone user only; disconnect beyond 10 m, entering a vehicle or incapacitation. Cable attaches sensibly without jagged piles. Ordinary cars do not offer an armored infantry phone.
- [ ] **IC-04, aircraft and car.** Repeat crew/passenger/all-call in a helicopter with gunner/passenger firing seats. Expected: seat classification is correct. Ordinary car uses proximity cabin behavior, not the armored/aircraft intercom network. Personal radios and vehicle radio reception still work.

## 4. Proximity, background audio and music

- [ ] **AUD-01, baseline acoustics.** Walk around walls, doors, street corners and vehicle cabins while B talks and A plays music. Expected: smooth obstruction/muffling, sensible street routing and stable positioning. No synthetic voice/music echo or reverb returns. A separate receiving radio loudspeaker reproducing a transmission is valid, not synthetic echo.
- [ ] **AUD-02, background and lips.** B transmits with game background audio on while C supplies engine/gunfire sounds and A listens. Expected: actual surroundings can be heard during radio transmission, without replay loops of received Fieldlink voices/music. Check hiss/level controls and mouth movement on proximity, radio, intercom and phone; music alone must not drive talking lips.
- [ ] **AUD-03, local controls.** B plays belt-speaker music; A lowers/mutes that nearby speaker while C listens normally. Then A mutes B's music specifically and C plays a different source. Expected: changes affect A only, B's voice remains audible, C's music remains audible, and changing source/reconnecting does not bypass B's saved player mute. Unmute restores playback.
- [ ] **AUD-04, music lifecycle.** Exercise driver/current music-controller aux handoff, vehicle playback and a portable speaker. Add a song and Refresh Music: it appears without restarting current playback or clearing the shared queue. Destroy a portable speaker: it disappears and stops sound without causing an explosion or leaving an emitter. Join afterward and verify cleanup.

## 5. Propagation and jamming

- [ ] **RF-01, ridge/valley and cover.** First with jammer off, compare open line of sight, ridge-to-ridge and a terrain-hidden valley team. Test each direction, exposed/inside-building/closed-cabin antennas, and SR/LR frequencies with their correct radios. Expected: Realism responds to the link's terrain and surroundings with smooth recovery; Arcade removes terrain/cover penalties but retains configured distance limits. Do not expect identical SR/LR ranges or guaranteed reception beyond equipment range.
- [ ] **RF-02, boosters/towers.** Compare one known marginal route with booster off/on and tower relay off/on. Check the Signal Tool, movement out of coverage and tower destruction. Expected: enabled infrastructure improves eligible links; disabled/destroyed infrastructure stops doing so; no duplicate relay audio or indefinite stale route.
- [ ] **JAM-01, Arcade.** Establish clear reception, activate the jammer and move the receiver through its edge/directional cone. Keep a receiver outside while the transmitter-to-receiver line crosses the footprint. Expected: receiver coverage controls interference, not merely line crossing. Matching band is affected; unrelated band is not. Test warm-up, rotation, transport, shutdown and destruction.
- [ ] **JAM-02, Realism.** Compare exposed and terrain-shielded receivers at similar distance, strong/weak radio links and overlapping jammers. Repeat a placed radio and tower route. Expected: interference responds to signal versus receiver interference and recovers smoothly. Proximity, music and intercom are unaffected; radio audio from a jammed physical set can legitimately fail. Record frame-time changes with multiple devices.

## 6. EMP

Use a small, recorded radius and short timer first. Keep a fresh mission copy for irreversible/permanent settings. Change one resistance/recovery setting at a time.

- [ ] **EMP-01, activation and effects.** A fires a Zeus pulse, then uses an Eden trigger, synced object/vehicle interaction and Zeus-configured device. Expected: correct center/range, nearby sound/visible effect, usable ACE/scroll action, no duplicate activation, and reusable cooldown/one-shot rules. Repeat with Zeus body outside but camera near the pulse. Effects-off suppresses configured effects without changing unrelated audio.
- [ ] **EMP-02, immunity and boundaries.** Test an unprotected target, 100-resistance target, just-outside-radius target and the emitting vehicle with occupants/attached equipment. Expected: immunity/outside targets survive; source vehicle is protected from its own pulse. A separate external pulse still uses its configured resistance. Check category default, class override and per-object override, including intercom-specific protection.
- [ ] **EMP-03, equipment retention.** Test carried/placed radios and monitors, vehicle radio/intercom, infantry phone, tablet, phone, signal tool/programmer, speaker, jammer, booster, tower and rescue beacons. Expected: applicable electronics disable, but inventory, tuning, plans and settings are not deleted. Unaffected equipment and ordinary proximity remain usable. Record unsupported third-party electronics separately.
- [ ] **EMP-04, recovery.** Arcade follows configured recovery; Realism vehicle recovers through ACE engineering/repair and equipment through configured timer or repair policy. Test a repeated pulse, zero timer (no automatic recovery) and pre-existing battle damage. Expected: no early recovery/reset by dropping gear and no unintended healing of other damage. Run vanilla repair separately in the no-ACE session.
- [ ] **EMP-05, locality and JIP.** During an outage, transfer/drop/deploy equipment, change vehicle driver, disconnect/rejoin C and then recover the target. Expected: all machines agree on remaining outage/recovery and settings survive. Compare before/after frame times and look for repeated search stutters.

## 7. Tablet, planning and organization

- [ ] **TAB-01, OrBat/slot login.** Spawn into preconfigured squad slots, acquire tablets, respawn and swap slots. Expected: correct branch/role login, assigned radio information and OrBat membership. Platoon leader manages permitted squads; BFC can correct company/platoon membership; ordinary members browse without acquiring edit rights.
- [ ] **TAB-02, BFT and sharing.** A/B/C place and share markers as BFC, platoon/squad leader and ordinary member; rotate roles as needed. Expected: BFC side-wide, platoon within its platoon and squad within its squad; permitted leaders can explicitly share onward. Edit/delete permissions hold. C changes to opposing side: protected markers/operations/messages do not leak. Friendly AI group tracking is visible to permitted tablet users when enabled; enemy groups remain hidden.
- [ ] **TAB-03, map UI.** Check readable fixed-size labels/readout at extreme zoom, map click, six/ten-digit grids and map-type change. Test marker menu edges, formation dots, artillery/mortar symbols, arrow/ambush rotation, and private-plan Ctrl rotation/Alt resizing with original and rebound controls. Artillery units look like artillery on other clients. Open/close Debrief repeatedly: no one-time-only flash failure.
- [ ] **TAB-04, Op Board workflow.** A builds two irregular polygon phases with point edits, private markers and drawings. Confirm Phase stays on the map; Complete Placement returns to phase editing. B/C cannot see the private work. Publish: both receive the same plan, phases, labels and clipped content. Edit privately, then Publish Changes. Phase switching, manual/automatic advancement where configured, and C joining late agree across clients.
- [ ] **TAB-05, portable planner and saves.** Export an editable plan, refresh the file list and load a same-terrain plan to publish it; wrong-terrain load is blocked. Existing operation is not replaced unless explicitly selected. Save a named tablet setup including function keys, change it, restore and restart Arma. Expected: correct data/functions return, app Back/history and reopen-last-app work, and personal settings do not leak between players.

## 8. Reconnect and final regression

- [ ] **LIFE-01, loaded mission join.** C joins after markers, operations, OrBat, a music source, handset station, jammer and EMP outage already exist. Expected: current authorized state, working interactions and no duplicate sound/actions. C's personal programmer remains personal.
- [ ] **LIFE-02, failure cleanup.** Disconnect a transmitter/handset user/music controller, respawn, delete a Zeus-created station, and restart the mission. Expected: no stuck PTT/all-call, occupied handset lock, ghost source, stale marker authority or recurring stutter. Reconnect and run RAD-01 again.
- [ ] **LIFE-03, evidence.** Save client/server RPTs and recordings. Reproduce important failures once with RPT Debug enabled, then return it off. Record remaining untested cases and the exact build for every attempt. Stop the session with a short agreed bug priority list.

## Extended checks if time remains

Do not silently mark these passed because the core pass worked.

- [ ] **EXT-01, support requests.** A requests support; B/C rotate pilot, artillery and requester. Check request receipt/status/cancel, gameplay pin, readable artillery-computer target marker when enabled, and overlay fallback when disabled. Verify no duplicated target after reselecting/closing UI.
- [ ] **EXT-02, orders/messages/medical.** Send text, orders, drawings and casualty/support information through tablet roles. Check recipient scope, replies/acknowledgements and reconnect. Run the medical addon configuration actually used for the event; do not generalize one configuration to others.
- [ ] **EXT-03, phone.** Call/answer/hang up, busy/unavailable recipient, death/reconnect and private audio isolation. Deferred smartphone video/media/group-call features are not part of this checkpoint.
- [ ] **EXT-04, Zeus hearing.** A tests camera only, camera plus body, and camera plus selected B/player or vehicle while B/C speak. Expected: correct listening points; selected vehicle communications available; overlapping paths heard once; A still transmits from the body and personal radios. Closing Zeus/revoking access stops monitoring and does not expose private phone calls.
- [ ] **EXT-05, rescue beacons and signal tools.** Personal/vehicle beacon deployment, pickup, saved loadout, authorized display, signal location and reconnect. Test booster/jammer device interactions and hacking with allowed/denied users.
- [ ] **EXT-06, no-ACE session.** Restart using a separate matching client/server preset without ACE. Verify scroll handset/device actions, vehicle repair recovery, vanilla Arsenal and basic voice/radio. Disabling ACE in only one client is not a valid test.
- [ ] **EXT-07, custom equipment.** If testing the example addon, load the same example on all relevant machines. Check inherited models/ranges, item-specific native/HTML UI, handset/station interactions and EMP settings. Keep this separate from the base-mod acceptance result.
- [ ] **EXT-08, scale and soak.** Repeat walking/talking for 10-15 minutes with multiple placed radios, speakers, jammers and AI groups. Compare measured frame times to SET-04 and record object counts. Test a second terrain/vehicle pack where time permits.

## Cases that require more people or a separate session

- **All four active frequencies simultaneously:** ideal setup is one receiver with SR/LR and four independent transmitters on SR PRI, SR ADD, LR PRI and LR ADD. Three players can validate all pairs but cannot independently prove four simultaneous sources. Mark full concurrency Not tested until enough transmitters are available.
- **Four active plus scanner preemption:** add an independent scanned-frequency source if possible. Sequential three-player arbitration is useful but not full-load proof.
- **Several live squads/platoons and concurrent commanders:** three people can rotate roles and test permissions, not establish larger-company concurrency/performance. Use controlled opposing-side and commander-role rotations first.
- **Every mod/repair/terrain combination:** test the actual event preset first. Other combinations remain explicitly unverified.
- Field telephone networks, broadcast radio stations, smartphone expansion, Signal Scraper and TeamSpeak fallback are deferred systems, not acceptance requirements for 236.

## Separate compatibility retest: local build 238 only

The published checkpoint remains 236. These cases require deploying matching build 238 packages separately; they are not expected to pass on 236.

- [ ] **COMP-01:** Start Arma with original/modular cTab plus Fieldlink. Expected: Fieldlink disabled notice when entering a mission; no Fieldlink voice/music helper startup, functioning tablet/radio UI, or device runtime. cTab itself remains untouched.
- [ ] **COMP-02:** Repeat a cTab fork, dedicated-server startup, mission restart and late join. Each installation with cTab must remain disabled. RPT diagnostics appear only when Enable RPT Debug is enabled.
- [ ] **COMP-03:** Remove cTab from all launch presets and restart clients/server. Expected: normal Fieldlink initialization and basic radio/voice/tablet operation return. Saved personal data remains intact.
- [ ] **COMP-04:** Start with an unrelated tablet addon or Fieldlink example theme, without cTab. Expected: no false incompatibility block.

- [ ] **COMP-05:** Repeat with TFAR classic/beta, ACRE, Crows EW, TFAR Scribbles and CHTR TFAR Radio Setter, then combined. Verify each detected family is named with its reason, Fieldlink remains inactive, and ACE alone does not disable Fieldlink.

## Optional placed-radio Zeus retest: local build 239

- [ ] Place Configure Placed Radio onto each editable SR/LR station. Confirm correct-band Radio Net Plan entries, default PRI/ADD, codes and monitor selections. Apply and reopen; Cancel must preserve the old tuning.
- [ ] With two players, confirm new PRI/ADD reception and monitored-primary reception, plus handset retuning without gaining programming rights. Check JIP reception.
- [ ] Confirm noneditable/wrong/deleted targets cannot be configured, concurrent old revisions cannot overwrite newer ones, and normal Eden programming still works.

## Broadcast stations: local build 242

Use matching build 242 on the server and clients, with a server MP3 folder configured. These are new, unverified runtime acceptance cases.

- [ ] **BC-01:** Place the Broadcast Radio Station in Eden. Set name/frequency/range and a two-title server playlist with autoplay. Preview: the configured station starts. Also test first-use setup on the original communications hub.
- [ ] **BC-02:** ACE interaction and non-ACE scroll interaction open the station. Two players try to claim it; only one can change the queue. Close, walk away, die and disconnect in separate trials. Another player can claim it; music continues.
- [ ] **BC-03:** Zeus places a hub and Configure Broadcast Station on it. Configure an editable distant hub. Wrong/deleted/noneditable targets are refused. Remote configuration does not enable a distant character microphone.
- [ ] **BC-04:** Players on different factions tune vehicle radios and portable speakers by list and manual frequency. Join mid-song and reconnect. All hear the ongoing stream; no restart or duplicate playback. Pause one receiver without pausing the station.
- [ ] **BC-05:** Hold/release Broadcast station microphone with music playing and paused. Check ducking, silence after release, rebindings and focus loss. Close the panel/move away/disconnect while held. No stuck microphone or retransmitted received/game audio.
- [ ] **BC-06:** Add/remove tracks, page the catalog, skip, repeat and shuffle. Add a server MP3 and Refresh Library. Missing files/empty library give feedback. Duplicate station frequencies and invalid values are refused.
- [ ] **BC-07:** Arcade range boundary versus Realism terrain and active in-band jamming. Check moving vehicle reception, no stutter with several receivers and normal reception after jammer shutdown.
- [ ] **BC-08:** Destroy and EMP the hub and a receiver separately. Audio stops from affected equipment; timed recovery retains tuning/queue. Deleted hubs disappear from station selection.
- [ ] **BC-09:** Existing local music, four radio slots, proximity, intercom and phones still work. Check music personal mute/volume, aux ownership, outside/cabin settings, belt-speaker seat policy, AI hearing and transition back to local music. No voice echoes added.

## Results and bug capture

Copy a row per attempt. Do not erase the first failure when a retest passes.

| Test ID | Result | Tester/time | Expected versus actual | Video timestamp / RPT | Bug / retest build |
| --- | --- | --- | --- | --- | --- |
| | | | | | |
| | | | | | |
| | | | | | |

For each bug record: test ID, exact reproduction steps, sender and receiver, roles/seats, SR/LR PRI/ADD frequencies and protection match, Monitor state, active device, distance/terrain, mode/settings, mod preset, loaded builds, whether reconnect fixes it, and evidence. Do not post real private channel codes publicly.

**Stop-and-fix severity:** server/client crash, lost saved data, unauthorized private traffic/markers, widespread lost voice or persistent severe stutter. **High:** a core feature fails reproducibly without a reasonable workaround. **Normal:** localized usability/visual issue with a workaround.

Session outcome: ____  Core cases passed: ____  Failed: ____  Blocked: ____  Not tested: ____

Top fixes: 1. ____ 2. ____ 3. ____

References: [master tracker](Multiplayer-Test-Tracker.md), [historical three-player checklist](Three-Player-Test-Checklist.md), [radio channels](../Systems/Radio-Channels.md), [placed radios](../Systems/World-Radios.md), [intercom](../Systems/Vehicle-Intercom.md), [EMP](../Systems/EMP.md), [jamming](../Systems/Jamming.md).
