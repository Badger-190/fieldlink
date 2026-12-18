# Mission radio presets

Initial presets implemented in 0.1.0.90. Build 201 adds paired channels, personal plans and scanning. See [Radio channels and scanning](Radio-Channels.md) for the current workflow and pending runtime checklist.

## Eden setup

1. Place Fieldlink > Radio Net Plan. No synchronization is required.
2. Open its attributes and choose Edit Radio Channels.
3. Fill the ten starting rows as needed. Add Channel creates more rows. Blank rows are ignored.
4. Enter a name, PRI frequency and optional four-digit code. Optional ADD frequency/code turns the row into a paired channel, shown on the Channels tab. Leave code blank to disable code protection for that slot. Leading zeros are preserved.
5. Choose Use Channels, then confirm the module attributes. Set Audience if the plan should be limited to one side; Everyone is the default.

Frequencies 100.0 through 512.0 belong to the 152. Frequencies 30.0 through 99.9 belong to the LR-20. Whole frequencies and tenths are accepted. There is no manual radio type selector. Names are limited to 24 characters and the combined mission plan to 128 presets.

## Radio use

Open the appropriate radio. The programmer is available even without mission presets. Frequencies contains single-frequency presets; Channels contains paired mission and personal entries; Audio contains personal listening controls. SET under PRI or ADD loads that frequency and optional code into that slot on the selected radio. The other slot, volume, speaker and ear settings are preserved. The programmer shows no codes. The normal radio CODE editor is unchanged.

Use paging for more than six entries. Show/hide preference is retained for each radio family during the current Arma session. The programmer follows the movable 152; the LR layout makes room for it. No separate Signal Tool item is required and this panel grants no Signal Tool apps.

## Zeus

Place Configure Radio Presets to open the mission plan editor. New, Save and Delete update the shared plan during play. Each entry has name, PRI frequency, optional code, optional ADD frequency/code and audience. Concurrent edits use revision checks; a stale editor reloads the current plan instead of overwriting it. Deleting a preset does not retune radios that already used it.

## Validation checklist

- Create and reopen an Eden table, including more than ten rows, then save/reload the mission.
- Test both frequency bands, blank codes and a leading-zero code such as 0042.
- Verify PRI and ADD on multiple radio instances without modifying the other slot.
- Check paging, hide/show, handset movement and screen clipping at different UI scales.
- Edit through Zeus while another player's programmer is open; test concurrent curator edits.
- Verify audience filtering, late joiners and dedicated-server assignment.

Offline validation covers input normalization and slot mutation. HEMTT compilation does not establish editor UI or multiplayer runtime behavior.

## Radio audio and local status (build 182)

The radio panel displays local readiness or failure: disconnected, audio unavailable, inactive, transmit unavailable, microphone muted, no active radio, ready, or transmitting SR/LR. A small gameplay indicator appears during transmission. READY and TRANSMITTING do not prove a recipient received the call. Channel, encryption and range failures are not guessed from silence.

Configure Addons > Fieldlink Client and Server > Client contains client-local Radio background hiss (default 0.2), Transmit game background audio (on by default) and Game background level (default 0.25). Hiss is generated only during received radio frames, follows radio volume/ear routing and also affects physical radio loudspeakers. It is independent of weak-signal degradation and does not affect proximity, music, phone or intercom paths.

When game background is enabled, actual Arma output is band-limited and mixed into the sender's radio frames while PTT is held. It never enters the separate proximity or phone frames. Menus, map, inventory, curator, ACE interaction, arsenal and mission music close the SQF gate; stale gate updates expire after one second. Background is bounded below speech and follows the sender's game effects volume. Other mods' sounds and vanilla VON inside Arma may be captured; there is no per-sound engine API filter. Mission music detection uses MusicStart/MusicStop events.

FieldlinkAudioHost.exe is bundled beside fieldlink_x64.dll. Fieldlink automatically asks the desktop shell to start it hidden, outside Arma's process tree. All Fieldlink native voice and music playback uses the helper when available. It exits after 15 seconds without clients. No manual launch, virtual audio device, service, administrator elevation, TeamSpeak plugin or extra network port is required. If separation fails, ordinary playback falls back locally and game capture stays disabled. Do not omit the helper from client packages. Dedicated servers do not need to launch it.

Capture is client-configurable and process-specific, with no whole-desktop capture fallback or recording to disk. Windows process-loopback support requires build 20348 or later, per [Microsoft's API sample](https://learn.microsoft.com/en-us/samples/microsoft/windows-classic-samples/applicationloopbackaudio-sample/). Unsupported capture leaves ordinary voice available. Launch integration uses the documented [desktop shell automation](https://learn.microsoft.com/en-us/windows/win32/shell/ishelldispatch2-shellexecute), then validates that the helper is outside the captured process tree.

Reference provenance: TRE 1.1.0.1 extracted reference tree, sys_core/fnc_radioBackgroundPFH.sqf and related settings, read only. This implementation uses original Fieldlink code and Windows APIs, not TRE code/assets or a TeamSpeak dependency. Native helper/capture files remain owned by addons/voice/native; radio settings/status remain in addons/radios.

Validation: synthetic native regressions plus an actual Windows process-capture probe exercise automatic helper launch and exclusion of helper playback. Arma menus, game effects, simultaneous radio/music, dedicated multiplayer and OS failure behavior still require in-game validation.

Build 183: the gameplay transmit overlay uses two lines (SR/LR: PRI/ADD and CH: channel), anchored at the bottom-right safe-zone corner. The radio panel retains readiness and optional background status.
