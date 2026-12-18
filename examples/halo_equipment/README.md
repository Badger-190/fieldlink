# Fieldlink Halo Equipment Example

An independent, unofficial Halo-inspired equipment addon for **Fieldlink 0.1.0.215 or newer**. Six radios and three tools demonstrate item-bound UI providers with original artwork. Fieldlink is the only equipment-mod dependency. No TFAR, ACRE, OPTRE or other Halo mod is required.

## Use the test package

1. Extract `Fieldlink-Halo-Example-0.1.0.1.zip` outside the Steam Workshop directory.
2. In Arma Launcher, add the extracted `@Fieldlink_Halo_Example` folder as a local mod, alongside Fieldlink and its normal dependencies.
3. Equip one of the items below through Arsenal. Use the normal Fieldlink radio, tablet or signal-tool control. Its interface is selected automatically, with no global theme change.
4. Equip **UNSC COMSEC Programmer** to override the programmer panel. The Halo radios already include that panel without requiring the programmer item.

For multiplayer, load the example on the server and every participant. The local test package is unsigned; production signature configuration is separate. No Workshop installation or publishing is performed by these tools.

| Item | Classname |
| --- | --- |
| ODST Wrist Radio (SR) | `ib_halo_odst_sr` |
| ODST Wrist Radio (LR) | `ib_halo_odst_lr` |
| SPARTAN Helmet Radio (SR) | `ib_halo_spartan_sr` |
| SPARTAN Helmet Radio (LR) | `ib_halo_spartan_lr` |
| MARINE Handheld Radio (SR) | `ib_halo_marine_sr` |
| MARINE Handheld Radio (LR) | `ib_halo_marine_lr` |
| UNSC TACPAD | `ib_halo_tablet` |
| UNSC COMSEC Programmer | `ib_halo_programmer` |
| UNSC Signal Recon Tool | `ib_halo_signal` |

Each radio has 256 hidden identities. Place the unnumbered class in Arsenal/loadouts. SR/LR inherit Fieldlink's existing ranges, frequency bands, encryption, channel scanning, presets, audio and network behavior. LR examples are inventory radio items, not new backpacks. With several radios carried, the RADIO control switches the selected radio and its interface.

**Scope:** the wrist and helmet designs are on-screen interfaces. As requested, world/inventory models use the existing Fieldlink models. Nothing is attached to an ODST arm or Spartan helmet, and there is no armor dependency. The tablet retains native BFT/map/feed geometry and all app permissions. The signal tool retains its detection, beacon, hacking, resize and pin actions. New gameplay systems are not introduced.

## Source and customization

- `addons/main/config.cpp`: item families and `CfgFieldlinkUIProviders` registration.
- `addons/main/fn_layout.sqf`: native radio, programmer, tablet and signal-tool presentation hooks.
- `addons/main/fn_render.sqf`: presentation-only radio readout. Core actions/state remain Fieldlink-owned.
- `addons/main/fn_cleanup.sqf`: removes the display's render callback when closed.
- `addons/main/layouts.sqf`: generated radio geometry, shared with design previews.
- `addons/main/ui/`: original SVG artwork, PNG previews, runtime PAA textures and generated tablet document.
- `addons/main/tablet.css`: tablet skin, including a different home app grid; map/feed overlay pages remain transparent.
- `tools/generate.py`: regenerates six radio families, artwork and the tablet document from the local Fieldlink source. `TABLET-SOURCE.txt` records its hash.
- `tools/preview.py`: browser design previews, not in-game screenshots.

Use unique class/provider/function names in your own addon. Inherit the appropriate Fieldlink item; retain its capability/band properties. Set `fieldlink_uiProvider` on the item. Radio families also need `fieldlink_radios_family`, `baseWeapon`, `ace_arsenal_uniqueBase` and numbered children. No source files in Fieldlink need replacing.

## Build

From this directory inside the Fieldlink checkout, run `./Build.ps1`. Developer tools: HEMTT, Python with Pillow and Playwright, Playwright Chromium, and Fieldlink's SQFVM test runner at `work/sqfvm/sqfvm_windows_x64/sqfvm.exe`. The script regenerates source assets, validates the example, builds its separate PBO, and creates a local test mod and ZIP under `dist/`. It never edits or rebuilds the main Fieldlink mod or touches Workshop.

## Validation

Offline checks validate all 1,536 numbered identities through Fieldlink's production family resolver, item capabilities, provider declarations, radio control bounds, tablet bridge behavior, map transparency, source hashes and example syntax/build. See `VALIDATION.md` for recorded results and remaining in-game tests. Design previews are under `previews/` and are not packaged into the runtime mod.
