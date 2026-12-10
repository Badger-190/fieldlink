# Fieldlink foundation handoff

## Local project

- Project: `E:\Arma\Ironburrow Mods\Fieldlink`
- Build configuration: `.hemtt/project.toml`
- Addon source: `addons/main/config.cpp`
- Single version source: `addons/main/script_version.hpp` (0.1.0)
- Addon class and PBO: `fieldlink_main`, `fieldlink_main.pbo`
- Prefix: `fieldlink`; reserved script namespace: `FIELDLINK` / `fieldlink_fnc_*`
- Explicit virtual PBO path: `z\fieldlink\addons\main`, declared by `addons/main/$PBOPREFIX$`
- Mod metadata: `mod.cpp`
- Build directory: `E:\Arma\Ironburrow Mods\Fieldlink\.hemttout\build`

No Git repository was present or created. `version.git_hash = 0` permits builds without Git. No files outside Fieldlink were changed except verification records in the initiating chat's scratch directory. Existing `Reference` content was read only.

## Validation on December 2, 2026

`hemtt build` with installed HEMTT 1.23.1 completed successfully with no warnings after private signing key ignore rules were added. One addon config was rapified; one PBO and one root file were produced. No SQF or native code exists in this foundation.

Complete distributable inventory:

| Build-relative path | Bytes | Contents |
| --- | ---: | --- |
| `mod.cpp` | 273 | Fieldlink metadata |
| `addons/fieldlink_main.pbo` | 503 | `config.bin` (212 bytes), `script_version.hpp` (99 bytes) |

PBO inspection confirmed prefix `z\fieldlink\addons\main`, version `0.1.0`, and a matching stored/actual SHA1 checksum. Extracting and derapifying the packed config confirmed `CfgPatches >> fieldlink_main`, `versionAr[] = {0,1,0}`, empty unit/weapon lists, and only `A3_Data_F` in `requiredAddons`.

All 4,012 reference files retained their SHA256 hashes, lengths, paths, and last-write timestamps across the work. No reference content, DLL, SO, TeamSpeak plugin, or other mod addon is in the build. The build uses an explicit root include list plus reference/native exclusion patterns; `.gitignore` is additional version-control hygiene, not the build boundary.

These checks validate packaging and configuration only. No Arma client launch, dedicated-server load, or multiplayer verification was performed.

## Next steps, not implemented

1. Smoke-test the foundation in Arma 3 and inspect the RPT for config/load errors. A dedicated-server load check remains pending.
2. Define a small first radio/voice milestone and client/server architecture, including microphone capture, playback, voice networking, and the SQF/native interface. The intended direction is TFAR Beta-style radio gameplay without TeamSpeak; this foundation implements none of it.
3. Review public source and applicable per-file reuse terms before importing any code. YARD and TFAR are architectural research references only at this stage.
4. Implement and test an isolated voice prototype only when authorized, then add radio behavior and multiplayer validation incrementally. Introduce concrete dependencies and binary packaging deliberately when that work begins.

No integration with The Gilded Front, The Price of Conquest, or Zero Hour is decided or authorized. No remote, commit, push, release, publication, installation, or deployment was performed.

## Tool documentation consulted

- HEMTT configuration: https://hemtt.dev/configuration/index.html
- HEMTT single-source version and Git hash settings: https://hemtt.dev/configuration/version.html
- Installed `hemtt --help`, `hemtt new --help`, `hemtt build --help`, and PBO/config utility help.
