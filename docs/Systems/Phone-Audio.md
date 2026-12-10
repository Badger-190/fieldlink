# Phone and notification audio

## Implemented in 0.1.0.116

The phone uses a local HTML screen over the original handset artwork. Directory, dialing, physical buttons, draggable panel, server voice connection and SQF Snake rules remain. Snake keys still use the player's CBA bindings, including when the browser has focus. The HTML document receives data only and never interprets player names as markup. There is no external website dependency.

Phone Settings offers three ringtones and two vibration sounds, previews and Stop preview. Save settings persists those choices and volume in the local profile. On-screen - / VOL / + controls (since 0.1.0.117) select levels 1 through 5, then Vibrate below level 1. Ringtone gain is 0.25 per level, with maximum audible distance 10 meters per level. Vibrate is private to the receiver. Full clips repeat after a 0.5-second pause, but call timing is independent of clip length. Ringtone 1 is approximately 94 seconds, so unanswered calls stop it before its first full loop.

Each listener creates local sound sources for nearby ringing phones. Attached emitters follow the carrier and are deleted at cancellation, answer, timeout, lost source, range exit or stale server data. Vibration and caller progress use stoppable UI sound handles. Nothing streams audio over the network: clients play installed files from server-approved call states.

The AI owner checks hostile local AI at most every four seconds while audible ringing is active. Within eight meters per volume level it applies reveal knowledge 1.5. This is a modest scripted hearing response, not a new AI movement controller. Vibrate does not reveal the carrier. First-person/vehicle attenuation, AI behavior and moving-source cleanup still require Arma testing.

## Call timeline

- Start: full dialtone clip, decoded duration 9.392154 seconds.
- At two seconds: receiver begins ringing and can answer.
- After dialtone: three callwaiting plays of 1.182018 seconds, separated by one-second pauses.
- At 14.938208 seconds: server denies further answers, stops receiver ringing and records one missed call.
- Caller hears the entire unreachable clip, 3.850159 seconds, then returns to idle at approximately 18.788 seconds.
- Answering connects voice and stops tones. Early hangup from either party stops tones and removes the paired call. Busy/unavailable calls play unreachable immediately.

Server requests verify ownership and revalidate phone possession, communication eligibility, pairing token and answer deadline. Missed calls are capped at 20 per player UID for the mission. The phone lists caller names/numbers and callbacks resolve the saved UID to the caller's current player object. Histories do not persist across mission restarts. Client state expires after three seconds without updates.

## Tablet preferences

Text messages use one of four selectable one-shot tones. General alerts have five selectable tones and an explicit notification function for future event callers. Both choices have preview buttons and independent volume controls: Mute or 20/40/60/80/100 percent, with no tablet vibration. Volumes apply to previews and delivered events, and save with tone choices, role, function keys and grid precision. Older profiles default both volumes to 100 percent. Existing six/seven-field profiles gain default audio choices during validation. Settings changes retain their controls and do not replay the opening animation.

Command-order and artillery-order events are not implemented in this change. Separate categories will be added when those event types exist. Phone text messaging remains deferred.

## Assets and provenance

Seventeen user-supplied files from `E:\Arma\Ironburrow Mods\Media` were converted to mono 44.1 kHz Vorbis quality 4. Originals were not changed. Phone assets belong to `addons/phone/sounds`; tablet assets belong to the new `addons/tablet/sounds` folder. Source `rintone1.mp3` is intentionally mapped to `ringtone1.ogg`. Original key/Snake point sounds remain. Retired the old synthetic phone ring and tablet message sound, its dedicated generator, and native phone list/cell renderer.

Implementation references: [playSoundUI](https://community.bistudio.com/wiki/playSoundUI) for private playback and the offset parameter, [Bohemia say3D](https://community.bistudio.com/wiki/say3D) for local attached sound sources, offset and cleanup; [playSound3D](https://community.bistudio.com/wiki/playSound3D?useskin=vector) documents why a static positional emitter was unsuitable for a moving phone.

## Validation and runtime checklist

- HEMTT build: 210 SQFs, ten PBOs.
- Production SQF-VM checks: 30 phone timeline/preference cases and 129 tablet profile/validation cases.
- Chromium: phone bridge startup, safe names, Settings, selection, missed-call dispatch, incremental Snake drawing, rebound keys, and tablet navigation/settings/scaled layout.
- Visual inspection: phone Settings and Snake browser previews.
- Pending solo: HTML placement/transparency on handset, physical keys, Snake controls and pause, previews and stopping the long preview, all volume steps, settings persistence, tablet text-tone selection.
- Pending dedicated/multiplayer: receiver starts after two seconds; answer at each phase; early hangup from both parties; six total ringbacks; late answer rejected; missed-call callback; different preferences per receiver; nearby listeners, entering/leaving range, vehicle/first-person audio, movement, AI and headless locality; death, item removal, jamming and disconnect cleanup; simultaneous calls; late join.

These checks do not constitute in-game or multiplayer audio validation. No installed mod was replaced, and nothing was committed, pushed or published.
