# Tablet support acceptance checklist

## Build under test

First implementation: 0.1.0.131. This is a pending in-game checklist, not evidence of multiplayer acceptance. Use a fresh mission with identical packages on server and clients. References were studied read-only; no reference addon is required.

## Setup

- Configure Addons > Fieldlink > Tablet Support: Split RTO into JTAC and Forward Observer, Detailed support forms, Allow medics to request Medevac. These are server-controlled settings. Combined/simple default; medic Medevac defaults on.
- Leaders assign Medic, RTO, Logistics or Artillery crew in the existing personnel roster, then Apply. Logistics and Artillery are exclusive support duties, not new login roles. First-pass artillery personnel use the existing crew queue, not a full Armor command system.
- Pilots log in under Air > Pilot. They must be alive, online, same-side and carrying a tablet. Boarding is not needed to appear in the directory. Aircraft name is informational; this first pass does not guarantee weapons, cargo capacity, remaining ammunition or supplies. Crews use Unable if unsuitable.
- The existing expanded unassigned access option grants both requester specialties and ground-provider duties. It does not turn a Crewman into a logged-in Pilot.

## Access and specialty, two leaders and two squads

- [ ] Combined RTO sees all seven request types, subject to resupply provider availability.
- [ ] Split RTO chooses JTAC or Forward Observer once, reconnects and retains that choice.
- [ ] Specialty request appears in the current leader's Alerts and Support inbox. Approve/Decline works; another leader cannot approve it.
- [ ] A pending request can be resubmitted to a new leader after a squad transfer.
- [ ] Expanded unassigned access grants both; joining an assigned squad restores normal selection and duties.
- [ ] Medic Medevac option grants no CAS/artillery permission; turning it off prevents new medic requests.
- [ ] Saved function keys and manually opening an app never grant server permissions.
- [ ] Logistics and artillery duty save, load, apply, removal, transfer, death and respawn behave correctly. Check My Squad labels.
- [ ] Enemy providers and requests never appear. Side changes clear local history and markers.

## CAS and map picking

- [ ] Simple CAS: choose provider, double-click BFT target, verify one request only.
- [ ] Detailed CAS: place IP/BP, Target and Egress in order. All dots visible; click a dot, then a new point to move it. Confirm returns the same draft.
- [ ] Ordinary map marker placement and drawings are suppressed during support picking and work afterward. Pan/zoom still works.
- [ ] IP distance is nautical miles, BP distance meters. Heading/target elevation/laser bearing Auto buttons use the selected positions. Target elevation is meters ASL; laser Auto assumes requester is designator.
- [ ] Requester grid is a snapshot. Smoke colors for target and friendlies remain independent. Laser/Other fields appear correctly.
- [ ] Callsigns, target grid, egress, remarks and optional timing survive sending and reassignment. Timing is descriptive and does not schedule firing.
- [ ] Changing server realism while a draft is open is revalidated when sent.

## Medevac

- [ ] Select BFT pickup or Use current position; moving afterward does not move the saved pickup.
- [ ] Radio frequency/callsign/suffix, five precedence counts and litter/ambulatory counts reach provider intact.
- [ ] Patient counts must total at least one and match. Invalid/mismatched totals produce an error.
- [ ] Equipment requires a choice; None is exclusive. Hoist, Extraction Equipment and Ventilator combine.
- [ ] Security single-select. Pickup marking Smoke Signal / None / Other; smoke color required.
- [ ] No line eight. Nuclear/Biological/Chemical optional and unchecked by default. No automatic ACE triage classification.

## Queue, delivery and pilot status

- [ ] Two requesters send to one pilot. Requests list oldest first; busy pilot still receives pending requests. Only one active request per provider; next requires manual acceptance.
- [ ] Accept on foot gives Accepted. Enter aircraft pilot seat gives En route. Within 2 km of CAS target or pickup/delivery point gives On station. Passenger seat does not trigger it.
- [ ] Complete is manual for pilots/logistics. Unable works before/after acceptance, with optional reason. Originator cancels unfinished requests.
- [ ] Cancellation/completion/Unable immediately suppresses that request's 3D markers after synchronization. Only the assigned provider can enable them; no global markers.
- [ ] Disconnect/death/duty removal alerts requester; reassignment preserves form/history and returns request to Pending. Previous provider cannot continue controlling it.
- [ ] Repeated sends with the same token create one request. Reconnect restores mission history. New missions start empty.
- [ ] Incoming requests and updates appear in Alerts with command-tone preferences and View support details. No replayed old alert sounds after reconnect.
- [ ] Transport sends pickup and drop-off; both markers labeled. Air and ground resupply accept selected/current position. Hide each resupply type when no eligible provider is online, keep busy providers and history.

## Artillery

- [ ] Adjust Fire and Fire for Effect use the same request/history. Optional fields and observer replies arrive unchanged.
- [ ] At My Command acceptance waits for observer Send Fire Command; crew cannot send that command on the observer's behalf.
- [ ] Adjustments appear after acceptance. Send Adjustment / Fire for Effect / Repeat append to the same request, not a new queue item.
- [ ] Optional Message to Observer delivers units, changes, rounds per tube, target number and time of flight. Firing finished and Report splash are messages only.
- [ ] Only the requesting observer can End Mission. Crew has Unable, never Complete. Observer can cancel or reassign. No automated aiming/firing, shell detection or ballistic calculation.

## Load, limits and remaining systems

- [ ] Measure server/client frame time and remote execution traffic with multiple providers, pending requests and a large history. Synchronization sends one changed request per response, three-second normal polling and 0.3-second backlog catch-up; no per-frame network stream.
- [ ] Verify the 256-request mission capacity and 64-update normal-history limits report an explicit error without deleting history; terminal closure still works.
- [ ] Request form aggregate text <=4000 characters, each field <=500; update aggregate <=1000. Verify long text, Unicode and HTML-like strings display as text and cannot execute.
- [ ] Tablet communication currently follows the existing tablet transport. A dedicated tablet jamming rule is not implemented or promised by this build. Test existing radio jamming separately.
- [ ] Recheck earlier pending multiplayer work: BFT hierarchy/marker visibility; squad assignment and role permissions; My Squad; native/communications Intel; helmet cameras; Medical/MASCAL; messages/alerts; squad orders, sharing, drawing colors/long strokes, individual completion/replay/debrief; Zeus audio-intel recording and recipient playback.

## Automated evidence

See Development-Handoff.md for final check/build/package results. Browser and SQF-VM checks do not test Arma locality, native map mouse events, 3D rendering, JIP or real server traffic.


## Branch roles and shared commander pool (0.1.0.132)

- [ ] With BFC limit one, log in through Infantry, then attempt BFC through Armor and Air on another player. Both must be rejected. Repeat with each branch occupying the slot and with a larger configured limit.
- [ ] BFC access, Command Team controls, inherited HQ view, marker management and side-wide drawings match across all branches. Enemy-side exclusion remains.
- [ ] Armor/Air BFC appears to authorized Infantry leadership. BFC sees new Armor/Air leader group markers.
- [ ] Save/load every new role. Loading a full BFC slot offers the correct branch entry role and preserves settings, not command permissions.
- [ ] Infantry squad/PL rosters show Medic/RTO only. An older saved Logistics/Artillery assignment cannot retain its hidden grant. BFC Command Teams keep identical controls in every branch.
- [ ] New Armor/Air native command workflows are not part of this login update; expanded unassigned access still works according to its server option.


## Armor crews and platoons (0.1.0.133)

- [ ] Vehicle Commander: create each crew type, name it, assign same-side logged-in Crewmen and apply. Verify individual crew group/leader changes and My Crew updates while tablets remain open.
- [ ] Crewman cannot edit crew type or membership, including forged requests. Wrong branch/side/role and duplicate identities are rejected. BFC access and shared role limits are unchanged.
- [ ] Armor PL: create a Tank platoon. Only Tank crews can be linked; repeat for Artillery and Mechanized. Check group IDs, leaders and memberships before/after linking: no group merger or rename.
- [ ] Transfer a crew to another platoon, remove it, and change crew type. Old platoon viewers lose its detailed vehicle tracks. Transfer a member between crews and into an Infantry roster: old access must be revoked.
- [ ] Four tanks with three crew each produce four vehicle markers for every linked crew member and PL, not twelve personal dots. Multiple crews in one vehicle produce one marker. A crew split across occupied land vehicles gets one per vehicle. Existing YOU arrow remains.
- [ ] Dismount, remount, change vehicle, destroy/capture a vehicle and reconnect. Check last-vehicle behavior and no enemy tracking. An unlinked crew sees only its own detailed vehicles.
- [ ] Same-side Infantry squad markers and other Armor platoon markers remain visible, without showing their individual crew members or enemy-side data.
- [ ] Commander/member disconnect, JIP, death/respawn, role/branch changes and side changes: verify identity-based records, engine group locality and prompt access refresh. Reapply deliberately if an engine group needs restoration.
- [ ] Save/load templates across missions. No authority is restored just by loading; invalid/offline new identities are rejected on Apply. Existing absent mission members can be retained. Test 24-member and 32-crew bounds, duplicate Apply and simultaneous transfers.
- [ ] Artillery crew commander appears once in support providers; ordinary crewmen do not duplicate the listing. Switching crew type revokes artillery duty; existing provider-unavailable handling alerts requesters.
- [ ] New pages work on tablet Fn buttons and saved settings. Polling must not interrupt typing. Check UI sizes in Arma and directory/network cost with a populated server.


## Optional All Units view (0.1.0.134)

- [ ] Default option disabled: no button for any role. A forced toggle request still returns only the normal permitted tracks.
- [ ] Enable server option, then test Infantryman, Crewman, Pilot and leadership accounts. Toggle shows only same-side tablet leaders with appropriate moving icons and crew/platoon labels. No enemy or individual member tracks.
- [ ] Toggle off restores original Infantry/Armor/BFC visibility and Groups layer preference. No app or command rights change.
- [ ] Disable server option while users have All Units active. Within the next synchronization the button and wider tracks disappear. Re-enable: normal view stays selected until clicked.
- [ ] Login/reconnect/respawn/side change defaults to normal view. Dead, disconnected and changed-side leaders disappear. Check observer data on both sides of the server.
- [ ] Drawing tools, order/support location selection and tablet scaling coexist with the header button. Measure snapshot traffic with populated leadership rosters.


## Air organization and accepted-support tracking (0.1.0.135)

- [ ] Two pilots choose different aircraft types; Flight Commander links both. My Flight shows the mixed types. Squadron Commander links that flight. Verify all original Arma group IDs, leaders and members remain unchanged.
- [ ] Pilots/Flight Commander see their own flight; Squadron Commander sees all linked flights. Another flight, enemy-side player and unauthorized role must not inherit detailed tracks. Shared aircraft yield one marker.
- [ ] Move pilots between flights and flights between squadrons. Remove a member, change role/branch/side, disconnect, respawn and JIP. Old hierarchy visibility must stop where appropriate; roster records must reconnect by identity.
- [ ] Save/load templates across missions, revalidate offline/new identities, and test repeated Apply, simultaneous transfers and the 32-link bound. Saved app shortcuts never grant permission.
- [ ] Pilot and flying Flight/Squadron Commanders receive support requests; directories show their declared type. Type does not automatically prove weapons/cargo capability.
- [ ] With limited BFT, submit each air request: Pending reveals no provider track; acceptance adds it only for the requester. Track on foot and in an aircraft. Complete, Unable, cancel, reassign, death and disconnect revoke the extra track. Existing normal hierarchy tracking may remain.
- [ ] Detailed support forms enabled: CAS allows IP/BP, Target and Egress placement/relocation/confirmation even during solo form exploration. Simple mode offers only the target. End-to-end delivery still requires an eligible provider.

## Mechanized attachments (0.1.0.135)

- [ ] Apply Infantry squad and Mechanized crew rosters. Attach through the squad's Attachments & Engineers page. All squad members see the vehicle; all crew members see the squad leader. Neither Arma group nor the Armor platoon membership changes.
- [ ] Tank and Artillery crews cannot attach, including forged requests. Other-side crews remain unavailable. Check the eight-crew bound and one-squad-per-crew transfer.
- [ ] Either leader detaches; visibility disappears unless independently granted. Change crew type, remove a squad/crew member, switch role/side, and test reconnect/JIP. No old assignment should leak tracks.

## Engineers and services (0.1.0.135)

- [ ] BFC/PL/SL roster leader assigns an individual engineer; crew commander enables Engineer / Recovery crew. Engineer app appears without adding a login role or granting repair/rearm capability.
- [ ] Engineer chooses Repair, Rearm, Recovery and Refuel in any combination. No selection displays Engineer. Choices belong to that engineer, not their commander.
- [ ] All friendly branches/platoons see engineers in limited BFT with All Units disabled. Other-side players do not. Test on foot, in a shared vehicle, dismounted, unconscious, dead, disconnected and captured/enemy-occupied vehicle.
- [ ] Multiple engineers sharing a vehicle produce one visible marker with service labels. Ensure these extra tracks do not duplicate normal member/vehicle tracks.
- [ ] Remove duty, transfer to another roster/crew, remove roster membership, change branch/side and reconnect. Stale services alone must not grant Engineer app access or a public marker. Crew duty remains independent of vehicle crew type.
- [ ] Confirm multiplayer packet size/frame time with many flights, attachments and engineers; these use ordinary tablet polling, not per-frame remote calls.


## Battlefield Commander operations and announcements (0.1.0.136)

- [ ] Log in as BFC through each branch. Confirm Op Board and Command Overview, side-leader Orders targets, shared BFC capacity, and no command editing for ordinary/expanded-solo/HQ roles. Other-side catalogs and plan IDs must not expose data.
- [ ] In My private draft, load/create a draft. Name it, build the whole plan on BFT, draw freehand/straight in different colors, and double-click to place objective/unknown/enemy markers. Another client must see none of this before Publish. Verify a second same-side BFC cannot fetch the private draft.
- [ ] Drag phase rectangles in each direction, cancel a drag by leaving the map, name and describe phases, reorder/remove them, and review clipping. Test horizontal, vertical, diagonal, crossing/re-entering and boundary-touching strokes. Check marker anchors on boundaries and modded terrain coordinates.
- [ ] Save private draft, reconnect, load it, publish, then edit without publishing. Readers must retain the old revision until explicit republish. Test interrupted chunk transfers, duplicate/reordered chunks, stale versions, role/side changes mid-transfer and editing during save. Save confirmation must not certify later unsaved edits.
- [ ] Browse as Infantryman, Crewman and Pilot. Preview must not replace the player's chosen overlay. Add one phase, Add All, hide, Follow Commander and Auto from here. Ordinary markers/drawings and order replay remain independent. Check new publication refreshes only published content.
- [ ] Auto must not advance when starting outside, teleporting outside after death, respawning, or reconnecting outside. Enter then exit alive advances once. Last phase remains last. Command-following must ignore local crossings; manual mode must ignore commander phase changes.
- [ ] Two BFCs change Current Phase on the same published operation; observers converge on server state. Separate sides and separate commander plans remain isolated.
- [ ] Command Overview leaders/orders/support summaries match current server state. BFC can inspect side orders without gaining another recipient's response controls. Test logout/death/reassignment and empty formations.
- [ ] Announce to whole side, each branch, an Infantry squad/platoon audience, Armor crew/platoon, Air pilot/flight/squadron and one player. Verify only intended currently logged-in recipients receive the message, selected command tone/volume and Acknowledge action. Mark as read alone must not acknowledge. Repeated acknowledgment is idempotent.
- [ ] Link Infantry squads into PL announcement audiences, transfer a squad, change leader role/side, and remove links. Include HQ plus linked squads only. No engine regrouping, BFT permission changes or unrelated squads.
- [ ] Recipient leaves/rejoins formation after an announcement: original acknowledgment roster remains unchanged. Sender reconnect sees retained history. Test overlapping audiences, duplicate send token, two-second send limit and 100-entry history bound.
- [ ] Test quoted text, multiline descriptions, non-ASCII labels, maximum-size plans/messages, JIP download, scale/layout and 30+ players. Measure remote packet volume and client frame time while moving with Command Overview open and displaying all phases. Chunking/build success does not establish engine packet safety.
- [ ] Regression: radios, notifications, BFT All Units, squad/crew/Air assignments, engineers, attachments, Orders/replay, medical alerts, support forms and Intel Library.


## 0.1.0.137: UAV app multiplayer checks

- [ ] Every Infantry, Armor and Air role, including each BFC login and expanded solo access, has UAV and can save/load it on F1-F6.
- [ ] Default Infantry shows friendly Darter-style UAV_01 drones only. Air shows other aircraft drones, Armor shows ground drones. Enemy, destroyed and unresolved-side empty drones are excluded.
- [ ] Test all three server classname settings with exact mod classes, inherited base classes, comma/semicolon/newline separators, invalid names, live changes and reconnect/JIP. Shared additions appear in each configured branch. Non-drones remain excluded.
- [ ] Spawn vanilla and mod drones with crews. Verify labels, fuel, condition, distance, side and driver/gunner operator names. Validate nearest-64 limit and network/frame performance with multiple open apps.
- [ ] No terminal, wrong-side terminal, compatible equipped terminal and mission-disabled connectability produce correct controls/results without inventory changes.
- [ ] Connect and Open terminal select the intended drone; native camera, waypoints, flight/driving and turret controls work. Another user's occupied control seat is not forcibly stolen by connection. Test two users and dedicated locality.
- [ ] Disconnect releases the current terminal; reconnect works. Close/reopen tablet and verify existing engine connection persists. Confirm native terminal remains separate from Fieldlink branch filtering.
- [ ] Destroy/delete drone, change side/branch, lose tablet, die or close page while awaiting a reply. Stale replies must not connect or open another screen. Timeout remains retryable.
- [ ] BFT locate displays a correctly labeled fixed snapshot without granting persistent wider BFT visibility.
- [ ] Regression: helmet feeds, support forms, settings, Op Board, announcements and tablet function buttons.


## 0.1.0.138: Settings organization

- [ ] Confirm all five new Configure Addons categories and their sections, with no settings left under the former Fieldlink category.
- [ ] Verify previously saved client/server overrides and imported CBA setting exports still apply.
- [ ] Confirm UAV classnames under Fieldlink Tablet > UAV, beacon settings under Fieldlink Radios > Rescue Beacons, diagnostics under Fieldlink Debug and unchanged keybinding categories.


## 0.1.0.139: Optional medical adapters

- [ ] Vanilla without ACE still shows base-game data and no KAT/ACM calls; ACE alone keeps its existing readings, colors and injury preview.
- [ ] KAT 3.2: compare BP, HR, BR, blood level and torso SpO2 against the patient's live mod state, including fractional blood-gas saturation and unavailable data.
- [ ] Disable KAT airway/breathing and verify stale optional variables are ignored. Adjust KAT's oxygen unconscious threshold and check the tablet indicator follows it.
- [ ] ACM 1.4.8.1: compare BR, SpO2, BP/HR, airway/chest injuries, hemothorax, internal bleeding, clotted/wrapped wounds and splints with the patient's actual state.
- [ ] Confirm normal oxygen alone leaves the torso uninjured, living arrests remain Red and only dead patients are Black. Verify return toward normal readings after local treatment.
- [ ] Different patient owners, dedicated/JIP, patient locality transfer, squad reassignment, death/respawn and disconnect: no unrelated-patient data, stale data stays labeled and reconnected samples recover.
- [ ] MASCAL down/dead counts, medic-only squad visibility, BFT locator and read-only controls remain correct with each supported mod set.
- [ ] Missing optional components cause no undefined-function/variable errors. Loading both overhauls selects ACM data without claiming overhaul compatibility.
