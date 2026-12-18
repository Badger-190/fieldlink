# Standalone alternate layout example

Run `pwsh -NoProfile -File Build.ps1` from this folder to produce `dist/@Fieldlink_Equipment_Example` and a shareable ZIP. Add that mod folder through Arma Launcher's Local mod option alongside Fieldlink 217 or newer. See [the test checklist](TESTING.md). No Halo addon is needed.

The repeatable script stages explicit runtime files in `.build`, then uses HEMTT to build a separate addon. Alternatively, pack this directory as ib_example_ui_provider.pbo with Arma Addon Builder, preserving the supplied PBO prefix ib\example_ui_provider\addons\main. Equip Example Console SR or Example Console LR from Arsenal and open that radio. Its item selects the console UI automatically, with no tablet setting required. Example Phone, Tablet, Signal Tool and Programmer also bind automatically when carried.

This original demonstration uses a wide, flat console layout for both radios and the phone instead of stock device silhouettes. Live buttons and their existing actions are retained. The programmer moves to the right. Tablet and signal tool use a simple alternate frame tint as a minimal hook demonstration; music remains stock. Stock handset dragging is disabled for this example. It is a technical example, not The Gilded Front's final design.

The source is excluded from Fieldlink builds and is never installed or selected automatically. See the [provider API](../../docs/Systems/UI-Providers.md) for callback arguments, control roles, browser replacement, cleanup and fallback behavior. In-game geometry/focus testing is still required.

The two radio item families each include 256 hidden numbered identities in instances.hpp. Both inherit Fieldlink models and normal SR/LR behavior. They are example items, not final TGF radios. Their fieldlink_radios_family, baseWeapon and ace_arsenal_uniqueBase point back to the corresponding unnumbered custom item, preserving it through allocation and loadout saving.

## Custom capabilities (Fieldlink 0.1.0.217+)

The example SR has a 2.1 km nominal range; LR has 12 km. The same numbered identities inherit those values. Existing mission coefficients, terrain and boosters still apply.

The addon also includes Example Booster, Example Personal Beacon, Example Jammer and Example Vehicle Rescue Beacon. Their definitions are in equipment_items.hpp and equipment_objects.hpp. Models are inherited, but deployment/pickup and vehicle storage retain the custom classes. Personal beacons include all four side-bound inventory variants. To give a custom vehicle an Example Vehicle Rescue Beacon, set fieldlink_beacon_class = "ib_example_rescue" in its CfgVehicles class.

See [custom equipment authoring](../../docs/Systems/Custom-Equipment.md) for properties, supported bases and runtime checks. No example files are installed automatically.
