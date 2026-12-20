# Fieldlink incompatibility guard

Build 238 intentionally disables Fieldlink on any machine loading cTab or a detected cTab variant, Crows EW, TFAR (classic or beta), ACRE, TFAR Scribbles or CHTR TFAR Radio Setter. There is no bypass addon setting. Remove the detected incompatible mods from the launch preset and restart Arma to re-enable Fieldlink. This does not unload or modify other mods.

## Detection

A CfgFunctions preStart check inspects loaded CfgPatches, CfgFunctions tags, CfgMods identities/name/directory and the cTab_settings config class. It matches case-insensitive cTab-prefixed tokens, including cTab, ctab_main and prefixed fork identities such as BCE_cTab. It does not inspect arbitrary file paths, borrowed marker texture names or mission text. A completely renamed fork removing every cTab identity cannot be identified as cTab from these signatures alone.

The local read-only CTAB reference contains original cTab 2.2.2.5 and modular ctab_main 2.7.0.0 identities. No reference code/assets were copied. [Bohemia's function library documentation](https://community.bistudio.com/wiki/CfgFunctions) specifies preStart after addons are loaded and before the title screen.

## Disabled behavior

All ordinary addon SQF functions include main/script_function.hpp. That header uses the centrally defined FIELDLINK_RUNTIME_GUARD and returns false immediately when the local startup flag is set. This covers pre/post-init, per-object registration, native-extension entry paths, remote/server requests, modules, editor and device UI functions. It prevents voice/music initialization, helper startup, keybind/action registration, handlers and other Fieldlink runtime work. The check is a cached uiNamespace lookup, not a repeated config scan.

Only detection, the compatibility notice and default-off RPT Debug registration/logger remain available. On mission entry, an interface client receives a Fieldlink disabled dialog once the gameplay display exists. Dedicated machines have no UI; diagnostics respect Enable RPT Debug. Engine-authored errors are outside this logging policy.

Config classes cannot be unloaded by a script: Fieldlink items, modules and static editor entries can remain visible, but their runtime functions do not operate. An external script can still change Arma's ordinary item/config behavior; this is an incompatibility policy, not a security boundary.

Detection is per machine. Keep a consistent mod preset without these incompatible addons on the dedicated server and all clients when using Fieldlink. A client with cTab disables its own Fieldlink even if the server is clean. If only the server has cTab, its Fieldlink relay and server systems do not start; clean clients cannot obtain a working Fieldlink server through it. Removing cTab requires a game/server restart, not only a mission restart.

## Validation

Compatibility tests exercise cTab identities and config discovery, false-positive controls, a real radio request behind the shared guard, and all runtime function headers. Existing channel/placed-radio/EMP regressions run with the normal function bodies. Offline fixtures do not prove actual Arma initialization timing or popup rendering.

Pending runtime checks: load original/modular/fork cTab with Fieldlink on client and dedicated server; verify notification, no native audio/helper activity, no Fieldlink device actions or working modules; change/restart missions and JIP. Then restart without cTab and confirm normal voice/radio/tablet/placed-radio operation. Also test an unrelated tablet addon and the Fieldlink example themes to check for false positives.

## Extended identities and reasons (238)

Local read-only references identify crowsEW_main and its subsystem patches, CHTR_TFAR_Setter (ACE TFAR Radio Setter), Reeveli_TFAR_scribbles, task_force_radio and tfar_* patches. ACRE detection uses acre/acre2 identity tokens, including acre_main and acre_sys_core. ACE alone is not blocked. Case-insensitive token matching also recognizes mod names. Distinct families are deduplicated, while TFAR-dependent addons keep their own names.

The notice names each detected family and explains its overlapping tablet/BFT, radio/voice or EW/EMP responsibility, or its TFAR dependency. This is an intentional unsupported-co-loading policy, not a claim that every combination was tested to crash. No third-party source or assets were copied. The cTab-only bootstrap function names were replaced with general compatibility names, without legacy aliases.

Validation for 238: 27 matcher/guard checks, 12 config-discovery fixtures and 429 runtime function-header checks. Fixtures also verify that detected reasons reach the notice state. Runtime tests must cover each blocked family individually and combined, including dedicated/JIP and clean restart. Native audio is unchanged.

## Crows Zeus Additions exception (241)

Crows Zeus Additions 2.2 is allowed. Its optional crowsza_tfar patch does not require TFAR and registers its TFAR module only when TFAR is loaded. The exact patch identity is ignored by the TFAR name matcher, case-insensitively. This does not exempt any other loaded identity: CZA plus actual TFAR or Crows EW still disables Fieldlink. This corrects startup detection, not a claim of full multiplayer integration validation.
