# Future features

Ideas requested for later development. Entries here are not implemented or scheduled.

**EMP implementation moved to [EMP](Systems/EMP.md), build 233.** Code and local checks are complete; editor, multiplayer and compatibility acceptance remain pending.

## Deferred: smartphone

Agreed December 16, 2026. Separate smartphone item/interface built on Fieldlink services. Not implemented by the mouth-animation update.

- Voice calls, group calls, contacts, direct texts and group chats.
- FaceTime-style video calls, with front/rear camera switching and camera on/off while retaining audio.
- Camera app for photos and video, front/rear switch, gallery and files in a Media folder beside the installed mod. Storage limits/deletion and capture feasibility remain to be designed.
- Private earbud music, no world emitter or AI hearing event.
- BFT-powered GPS, pin-able during gameplay and centered on the player's position, preserving BFT visibility permissions.
- Wallpapers, themes, ringtones, notifications, games, calculator, notes, soundboard, broadcast-station listening and music controls.
- Video capture/rendering, bandwidth, performance and supported recording quality require a feasibility prototype. No promise of a particular quality or frame rate.

## Broadcast radio station: implemented locally

Build 242 adds public, server-owned broadcast music and optional presenter microphone announcements through the communications hub. Includes Eden/Zeus/player setup, station frequency/range, Arcade-default reception, optional Realism attenuation, queue controls and vehicle/speaker tuning. See [Broadcast Stations](Systems/Broadcast-Stations.md) for setup, limits and pending multiplayer acceptance. Custom deployable CONEX/indoor models and separate antenna equipment remain deferred. Live internet radio below is a separate future feature.

## Deferred: live internet radio stations

Agreed December 18, 2026. Add real live internet radio stations to the music radio alongside local songs, with a station list and tuning controls. Playback should work through vehicle radios and portable speakers while respecting existing volume, distance and personal mute controls. This is separate from the player-operated broadcast station system above.

Study how Live Radio handles streams before choosing an implementation. Supported stream formats, station sources, buffering, reconnect behavior and multiplayer playback synchronization remain design and feasibility work. Deferred only, not implemented or scheduled.

## Field telephone models and network

Requires three models: placeable phone box, cable reel and junction box. Junctions connect multiple cable runs into a full network. Ringing, calling versus shared conversations, cable limits, damage and recovery remain design work.

## Other backlog decisions

- Signal Scraper: deferred PvP/intelligence feature.
- TeamSpeak compatibility: distant back burner.
- Commercial hosting-provider support: removed from requested scope.
- TRE jamming review and further radio propagation improvements remain active future work.
- AI radio usage remains planned; behavior is not yet agreed.
