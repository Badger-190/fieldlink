# Fieldlink

**An integrated communications and battlefield coordination mod for Arma 3.**

Fieldlink brings positional voice, short- and long-range radios, vehicle intercoms, tactical planning, electronic warfare, and shared music into one system. It uses its own native audio transport and does not require TeamSpeak.

[Get Fieldlink on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3854082067) | [Report an issue](https://github.com/Badger-190/fieldlink/issues)

## Features

- **Voice and radios:** positional proximity speech, adjustable speaking ranges, SR/LR radios, primary and additional frequencies, ear routing, personal channel presets, and channel monitoring.
- **Vehicle communications:** crew and passenger intercom networks, a combined-network transmit control, infantry phones, and shared radio handsets.
- **Placed radios:** mission-configured frequencies and channels, speaker playback, and handset operation through ACE interactions or fallback actions.
- **Battlefield coordination:** a tablet with Blue Force Tracking, shared markers, an order of battle, support requests, and private Op Board drafts with phases and publication controls.
- **Mission authoring:** Eden and Zeus tools for configuring equipment, radio plans, operations, and unit organization.
- **Music and broadcasting:** personal music, portable and vehicle playback, listener controls, and public radio stations using a server-owned music library and live announcements.
- **Electronic warfare:** radio propagation, jamming, and EMP effects with configurable Arcade and Realism behavior.
- **Customization:** equipment inheritance, custom radio ranges, and item-specific interface providers, including native Arma and HTML interfaces where supported.

Fieldlink is under active development. A successful build does not establish dedicated-server, join-in-progress, or persistence compatibility for every feature. Please test updates with your mission and mod set before an event.

## Requirements

- Arma 3 **2.22 or newer**, running the 64-bit executable.
- **CBA_A3** on clients and the server.
- Windows for the supplied native audio binaries. This repository does not provide a Linux server extension.
- **ACE3 is optional.** Fieldlink integrates with ACE when available and provides fallback actions for supported equipment.

Use matching Fieldlink versions on clients and the server. Keep the packaged DLL and audio helper with the mod rather than copying only its PBOs.

## Getting started

1. Subscribe to Fieldlink on the Workshop and enable it alongside CBA_A3 in the Arma launcher.
2. Remove conflicting communications mods from the loaded preset, including any server preset.
3. Open **Options > Addon Options** to configure Fieldlink. Rebind its controls through **Configure Addons** in Arma's controls menu.
4. Equip Fieldlink radios or a tablet through your mission's equipment system. Use the radio interface for direct frequency entry and the programmer for personal channels and monitoring.
5. For multiplayer, have the host configure the voice server address and ports below.

## Server setup

Fieldlink starts its voice and music services within the Arma server process. Players do not need to launch a separate voice application.

In the server's addon settings, under **Fieldlink Client and Server > Server**:

| Setting | Configuration |
| --- | --- |
| Voice server address | A hostname with a DNS A record, or an IPv4 address reachable by the players. Enter only the hostname/address, without a URL scheme or port. |
| Voice server UDP port | Defaults to **9988**. |
| Music UDP port | Uses the next port, **9989** with the default voice setting. |

Allow both UDP ports through the host firewall. If the host is behind a router, forward them to that computer. These are additional to Arma's game ports. Restart the mission after changing the voice address or port.

The default address, `127.0.0.1`, refers to the local computer. Set a reachable LAN or public address for multiplayer hosting. A DNS name must resolve to the host; entering one does not configure forwarding or the firewall.

Broadcast stations use a music folder on the **server**, not a folder on the operator's computer. Configure the server library before refreshing a station's catalog. Players use Scan to discover available stations.

## Compatibility

Fieldlink disables its runtime and displays a reason when it detects overlapping systems:

- Overlapping tactical tablet/BFT mods
- TFAR, including TFAR-dependent Scribbles and Radio Setter integrations
- ACRE / ACRE2
- Crows Electronic Warfare

## Native audio and source transparency

The release includes `fieldlink_x64.dll` and `FieldlinkAudioHost.exe`. The audio helper starts automatically when required by the playback system, so players do not need to launch it themselves. It separates Fieldlink playback from Arma game-audio capture to avoid feeding received voice and music back into radio transmissions.

The implementation is available for inspection:

- [Native extension and networking](addons/voice/native/fieldlink.cc)
- [Audio helper](addons/voice/native/audio_host.cc) and [helper transport](addons/voice/native/audio_host_transport.hpp)
- [Game-audio capture](addons/voice/native/game_audio_capture.hpp)
- [Shared music implementation](addons/speaker/native/)
- [Broadcast station implementation](addons/broadcast/native/)
- [Native tests](addons/voice/native/tests.cc)

Source availability supports inspection and local builds. It is not a claim of an independent security audit or reproducible binaries across different toolchains.

## Building from source

Use Windows with HEMTT, Arma 3 Tools for binarization, Visual Studio C++ x64 build tools, and a Windows SDK supporting the audio APIs used by the project.

From the repository root:

```powershell
# Compile and test the native components, then stage them for packaging.
powershell -NoProfile -File tools/Build-Native.ps1 -Test

# Validate and package the mod.
hemtt check
hemtt build
```

The native build script writes output to `work/native` and stages the DLL and helper in `include`. Add `-NoStage` to validate native changes without replacing the packaged copies. HEMTT's development package is written to `.hemttout/build`.

Building does not publish to Steam Workshop. Do not copy a development build over a subscribed Workshop installation unless you deliberately intend to replace that local copy. Model configuration files are retained for source/build use and excluded from packaged PBOs.

## Reporting problems

Please include:

- Fieldlink versions on the affected client and server.
- Whether the session is single-player, hosted multiplayer, or dedicated.
- The mission, loaded mod list, reproduction steps, and expected versus actual behavior.
- Relevant client and server RPT excerpts, plus a screenshot or short recording when useful.

For diagnostic logging, enable **Enable RPT Debug** in Fieldlink's addon options before reproducing the problem. It is off by default. Review logs for private information before sharing them, and turn debugging off after testing.

## License

See [LICENSE](LICENSE) for Fieldlink's license and third-party exclusions. Source visibility does not grant unrestricted redistribution rights.
