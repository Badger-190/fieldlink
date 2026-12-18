# Vehicle intercom networks

Implemented in build 0.1.0.225. Dedicated multiplayer acceptance remains pending.

## Speaking and networks

Armored vehicles and aircraft use automatic seat membership. Driver, commander, gunner and ordinary turret crew join Crew. Cargo and person-turret passenger firing seats join Passengers. Ordinary cars retain their existing proximity-only cabin behavior. Existing vehicle acoustic class overrides still apply.

Normal intercom speech uses the existing microphone voice activation. There is no ordinary intercom PTT. Hold combined-network PTT (default Ctrl+Shift+Space) to speak to both connected networks. This sends one intercom stream to each recipient, not two. Releasing the key restores normal network transmission; it does not change which network the speaker listens to. Microphone mute and incapacitation restrictions remain enforced.

A connected infantry phone joins Crew. It can use combined-network PTT, but never becomes ordinary proximity speech inside the vehicle. Its physical outside voice remains outside. Existing handset eligibility, one user and ten-metre limit are unchanged.

Proximity speech is still physically present. Occupants close enough can hear ordinary speech across networks or with headsets disconnected. Intercom separation is not soundproofing. No voice echo or new radio routing is introduced.

## Player controls

Configure Addons > Fieldlink Client and Server > Client > Intercom volume adjusts personal headset gain from 0 to 200%, default 100%. It does not alter radio or proximity volume. Since build 230, ACE interactions on the occupied vehicle provide headset controls and volume up/down. Connected headsets offer Disconnect headset; disconnected headsets offer Connect headset. Without ACE, equivalent scroll actions are provided. Actions apply to the local player only. Volume changes are stored through CBA's client setting API.

Configure Addons controls > Fieldlink / Client Settings exposes combined-network PTT, headset toggle and volume up/down. Only combined-network PTT has a default binding; the others can be assigned by the player. Keyboard and mouse bindings are forwarded through ordinary UI screens; physical release, display close, focus loss and Arsenal entry clear held all-call. Normal voice activation continues to follow the existing voice policy.

Entering a different vehicle or respawning reconnects the headset automatically. Changing seats updates network membership. Disconnecting is scoped to the current player/vehicle session. Server-validated all-call heartbeats expire after 0.75 seconds, preventing a stale request from keeping both networks open.

## Authority and integration

All implementation belongs to addons/voice; existing radios input matching and Arsenal detection are consumed through their function interfaces. The server derives vehicle and seat membership, verifies request ownership and living/conscious control policy, and supplies native relay state. Clients cannot select a vehicle or network through the intercom request. Native routing validates network membership again for queued receive audio. Client and server must use the same build.

Zeus selected-person listening follows that person's network/headset state. Selected-vehicle listening receives both networks, while retaining the existing single-path selection that avoids doubled audio. Own listening volume applies to monitored intercom.

Debug transitions use the shared default-off RPT gate. No new reference assets or runtime dependency were imported. CBA setting-set and ACE createAction signatures were checked against their upstream source; no source implementation copied.

## Validation

Production SQF tests cover driver, cargo, gunner, passenger firing seat, infantry phone, all-call expiry, disconnect, owner changes and spoofed requests. Native tests cover network separation, all-call, ordinary proximity fallback, disconnected send/receive, phone isolation, Zeus monitoring, queued-packet rejection, bridge validation and independent volume. Authenticated UDP tests cover crew/passenger separation, combined-network delivery without duplicates and headset disconnect.

Runtime checklist with three players:

1. Two crew and one cargo passenger in an APC: normal headset speech stays within networks; close ordinary speech can still be audible.
2. Hold/release Ctrl+Shift+Space from either group. All connected occupants hear one copy. Rebind to keyboard/mouse and repeat with tablet/ACE UI open.
3. Disconnect a headset, adjust volume, swap seats, exit/re-enter, respawn and reconnect. Check settings and no stuck all-call.
4. Use the infantry phone outside: crew replies work, passenger headset chatter does not leak, combined-net announcements work.
5. Repeat in a helicopter, including door gunner and passenger firing seats. Check a regular car remains proximity-only.
6. Zeus selected person versus vehicle, focus loss, Arsenal, incapacitation, death, vehicle destruction and JIP.
7. Confirm personal radios, vehicle radios, music and physical radio handsets retain their existing behavior.
