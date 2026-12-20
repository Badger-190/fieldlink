# Physical radios and shared handsets

Implemented in build 218. Arma and dedicated-server acceptance remain pending.

## Placing and configuring radios

Eden objects are under Fieldlink > Communications Equipment:

- Fieldlink 152 (Handset Station), `fieldlink_radio_152_station`.
- Fieldlink LR-20 (Handset Station), `fieldlink_radio_lr_station`.

Place them on a table or the ground using Eden positioning. They use the same original P3D/materials as their inventory counterparts. Numbered inventory subclasses already inherit these models, including when dropped in a weapon holder. This change does not regenerate painted assets or add separate handset geometry.

Open the object's **Fixed radio programming** attribute and choose **Configure Fixed Radio**. Since build 221, opening this editor reads the saved Radio Net Plan modules in Eden and appends compatible entries automatically. SR lists SR entries; LR lists LR entries. Exact duplicates are suppressed, and existing local rows/default/monitor selections are retained. Save the module attributes before opening the radio editor. Enter default PRI and ADD frequencies, or select a channel as Default. The editor starts with ten channel rows and supports adding rows up to 128. Each row has a name, PRI, ADD, Monitor checkbox and Default checkbox. Select at most one Default; none uses the two frequencies above. Clearing a row removes it when saved.

Monitor listens only to that channel's primary frequency. One scanned conversation is heard at a time; default PRI/ADD traffic preempts it, with a short quiet period before scanning resumes. SR supports 100-512 MHz; LR supports 30-99.9 MHz. Frequencies use 0.1 MHz resolution. Imported channels retain their PRI/ADD protection codes, including the PRI code used while monitoring. Codes are shown in row tooltips. A single-frequency Net Plan entry uses that frequency and code for both PRI and ADD. Manually created rows and the two fallback frequencies are unencrypted. The existing carried-radio encryption configuration is preserved when borrowing its handset.

Imported entries are a saved snapshot, not a live runtime link to the module. Reopening the editor discovers additional or changed entries without silently replacing an already programmed row. Use Plan commits changes to the attribute; accept the Eden object attributes to save them into the mission. Speakers start enabled. Players using a fixed handset cannot reprogram its tuning or scan list. Unconfigured objects, including Zeus-spawned stations, use stock band defaults with speakers on. Invalid imported attribute data falls back to those defaults and logs only when RPT debug is enabled.

## Zeus configuration (build 239)

Place **Fieldlink > Configure Placed Radio** on an editable Fieldlink 152 or LR-20 handset station. It opens the same fixed-radio programming screen used in Eden, at any distance from the curator's character. Compatible channels from the running Radio Net Plan are appended without replacing existing rows or their selections. Choose fallback PRI/ADD, a default channel, and monitored PRI channels, then click **Use Plan** to apply. Cancel makes no change.

The server verifies the requesting player, assigned curator, editable station, module and editor session. It validates the radio band and plan before updating both the saved runtime plan and cached receiver profile. The existing world-radio tick applies the new tuning and scan list; no audio routing changes. Concurrent stale saves are rejected with a reopen instruction. The editor session expires after 30 minutes and access is checked again at save. Runtime edits last for the mission, not the original Eden mission file. Fixed-handset users still cannot reprogram radios.

Validation: 17 production Zeus authoring checks with explicit engine/network shims, 63 existing physical-radio checks, and 39 compatibility checks passed. HEMTT check/build passed. Actual Zeus target selection, UI, dedicated/JIP and connected-handset retuning remain pending. Speakers and music controls were not changed.

## Handsets

Approach within three metres and use **Pick up radio handset** directly on a placed station. Carriers and dropped holders use ACE's **Radio handsets** menu. Stations also expose a scroll action with ACE loaded. Without ACE, equivalent scroll actions appear on carriers and dropped holders. A living carrier exposes their LR handset; dropped radios, corpses and fixed stations expose their available sets. Only one external handset user can attach to a physical radio at once.

While connected:

- The handset takes precedence over equipped radios for listening and transmitting.
- Existing configurable PRI/ADD PTT bindings control its two fixed frequencies. Either SR or LR key pair maps to the borrowed radio's band.
- The gameplay status shows the handset band and its PRI/ADD frequencies.
- The carrier can still listen. Transmit arbitration is per physical set: the first transmitter keeps the set while sending; the other cannot overlap. The short transmitter lease expires after traffic stops.
- **Hang up radio handset** restores ordinary radio controls. Moving beyond five metres, entering a vehicle, becoming incapacitated, dying, transferring the set to another holder, or deleting it also disconnects the handset.

The handset is a functional interaction, not an animated separate handset model or cable. The five-metre limit is measured from the radio object/carrier, not a modeled cord.

## Dropped and dead-carrier radios

Server-owned numbered radio identities retain tuning, codes, volume and speaker mode. Physical receivers continue receiving without a living carrier or connected voice client. A radio dropped while its speaker is enabled continues playing at its new location. A dead carrier's radio behaves the same until removed or destroyed. Retaking an item preserves its numbered state; moving it ends an existing borrowed connection.

Physical receivers use the radio's configured range and existing propagation. Carried-radio speaker output preserves vehicle cabin policy. Carrier and handset share one transmitter located at the physical radio, while ordinary proximity speech remains at the speaker's body. Native receiver bindings prevent duplicate carried/physical speaker copies and mute the local speaker copy for its handset user.

## Ownership and validation

`addons/radios` owns discovery, server state, attributes, interactions and handset controls. SR/LR addons own their concrete object classes and models. `addons/voice/native` owns independent physical receivers, audio routing and transmitter arbitration. Existing server radio identities are reused; no new persistence files or dependencies.

All clients and the dedicated server need the same updated native extension. Never mix this test build with an older server when testing handset behavior.

Offline checks cover profile validation and authorization with engine shims, plus real encrypted UDP tests for both bands: PRI/ADD reception, single scanned primary, priority, dead-carrier reception, speaker deduplication, handset transmission origin, simultaneous PTT rejection, range and deletion. These do not validate Arma model placement or ACE UI.

Runtime checklist:

1. Place both Eden objects on tables and ground; check texture, size, orientation and collisions. Save/reopen attributes and mission. Verify default and monitored channel selection.
2. Test with ACE and without it. Take and hang up both handsets with and without carrying your own radios. Check rebound PTT and tablet/ACE dialogs.
3. With three players, receive traffic as carrier and handset user, test competing PTT, change monitored traffic, and verify five-metre disconnect/restoration.
4. Drop SR/LR items on speaker, kill/incapacitate the RTO, pick up a corpse handset, transfer the radio, and clean up the corpse/object. Check no duplicate sound or orphan receiver.
5. Check closed vehicles, JIP, reconnect, respawn, custom radio ranges and identity-preserving inventory transfers on a dedicated server.

## Build 228 interaction correction

Placed stations and ground holders register a top-level ACE handset action because those prop classes do not necessarily define ACE_MainActions. Person interactions and self hangup retain their normal ACE parents. Registration tests pass; actual interaction visibility, pickup, release, shared listening and single-transmitter behavior still need in-game acceptance.

## Build 229 physical speaker resolution

World-radio entries include a fourth field containing the physical native peer ID. Existing three-field handset consumers ignore this extra field. Acoustic source lookup resolves nearby emitters by that ID, so raycasts ignore the radio's own object. Non-person emitters use an above-origin point from model bounds. A separate receiver's speaker may reproduce the transmitting player's voice; the transmitting set itself is not a feedback monitor. Native Realism tests verify this at 30 MHz, but actual placed-radio geometry and sound require in-game retest. All synthetic reflection playback has been removed, including remaining music reverb; ordinary muffling and street routing remain.

## Build 230 station lifecycle and bridge correction

Stations register through object initialization with periodic discovery recovery. Prop eligibility uses damage below 1 instead of alive. A direct config ACE action does not depend on the background scan; server pickup recovers registration for an eligible nearby station. Ground-holder menus remain dynamic.

Physical peer IDs use explicit decimal formatting in registration, scan, binding and revoke commands. The former scientific notation (6e+06 for 6000000) was incompatible with the native integer parser, preventing speaker registration. Production bridge-construction tests now cover that boundary; actual Arma sound and interactions still require retesting.

TFAR was studied read-only at Reference/TFAR, extracted config version 1.-1.0.341: static_radios/XEH_postInit.sqf, static_radios/functions/fnc_instanciatedRadio.sqf and core/functions/plugin/fnc_sendSpeakerRadios.sqf. Its physical-object settings and speaker discovery informed this investigation. No TFAR code/assets were copied and no upstream revision is asserted.

## Build 231 interaction initialization and discovery cost

Stations preserve inherited event handlers and use CBA Extended_Init registration. Client proximity checks bind a single direct ACE action to each station using the model interaction memory point, independent of server emitter metadata. The redundant config action has been removed. Scroll pickup remains available on stations with ACE loaded.

The half-second world update no longer searches the whole mission for five object categories. Creation events update a cached object list, and a scheduled five-second recovery scan yields between queries. Physical radio state and audio updates retain their half-second cadence. With RPT debug enabled, discovery/world-update/RF-path timings help distinguish recurring script cost from other frame-time sources. Debug stays off by default. Scheduled elapsed timings include yields.

ACE reference: [CBA-driven menu initialization](https://github.com/acemod/ACE3/blob/master/addons/interact_menu/XEH_preInit.sqf), [per-object action API](https://github.com/acemod/ACE3/blob/master/addons/interact_menu/functions/fnc_addActionToObject.sqf), and [action position/visibility](https://github.com/acemod/ACE3/blob/master/addons/interact_menu/functions/fnc_renderBaseMenu.sqf), inspected 2026-12-17 without copying implementation.

Retest both station models on ground and atop the arsenal crate, including ACE plus scroll pickup, hangup, five-metre release, Zeus creation, JIP and deletion. Compare idle/walking frame times with the previous recording; if stutters remain enable Fieldlink RPT debug for the reproduction. Confirm carried LR at 30 MHz still plays through the separate placed LR with the jammer disabled.

## Discovery and assignment recovery (build 248)

Physical radio stations, dropped weapon holders and radio backpacks are discovered once at startup, then tracked through creation events. There is no recurring five-second mission-wide discovery sweep. Deleted objects are pruned during normal updates. Existing audio and handset routing are unchanged.

If a previously completed assignment disappears before the server observes it, the client requests retirement of that pending reservation instead of acknowledging it forever. The server checks that the current player still carries a prototype and no longer carries the old identity. The identity remains reserved; a fresh one is allocated next. Existing dropped radios and delayed replies therefore cannot create duplicate identities. Enable RPT Debug for throttled assignment delivery, deferred and retirement diagnostics when reproducing a failure.
