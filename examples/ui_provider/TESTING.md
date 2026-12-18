# Fieldlink Equipment Example 0.1.0.1

Requires Fieldlink **0.1.0.217 or newer**, plus Fieldlink's normal dependencies. No Halo addon is required. This is a separate local, unsigned test mod using existing models. It does not install or replace Fieldlink.

## Load

In Arma Launcher, choose Mods > Local mod and select the `@Fieldlink_Equipment_Example` folder beside this file. Enable it alongside your local Fieldlink 217 test copy. Do not load a second Workshop copy of Fieldlink at the same time. For multiplayer, the server and all testing clients need both mods; a signature-enforcing server needs an appropriately signed package.

## Items in Arsenal

| Display name | Class | Test |
| --- | --- | --- |
| Example Console SR | ib_example_sr | 2,100 m nominal range |
| Example Console LR | ib_example_lr | 12,000 m nominal range |
| Example Booster | ib_example_booster | Deploy, collapse and recover the same item |
| Example Personal Beacon | ib_example_personal | Ground/belt, activate, pickup and retain custom identity |
| Example Signal Tool | ib_example_signal | Detect active beacons/jammers |

Additional Example Phone, Tablet and Programmer items demonstrate the existing UI hooks. The radios use the example console layout automatically. Items are visually based on stock Fieldlink models, so use their names to distinguish them.

For a clean range test, use one example radio and one stock radio of the same band on two players. Match frequency/code, set the relevant SR/LR coefficient to 1 and global propagation scaling to its default, disable tower relaying, keep boosters away, and choose clear terrain. Terrain and other environmental losses still apply. The custom transmitter's range does not extend the other radio's return transmission. Test both directions. Repeat with a booster within 50 m to check the existing 2x effect. Do not expect an exact audible cutoff on obstructed terrain.

Save/reload a kit containing each custom radio. The allocated numbered identity should return to the custom prototype in the saved kit and allocate a working custom identity when equipped.

Deploy Example Booster, then collapse it. Repeat with full inventory: the ground holder should contain Example Booster, not a stock antenna. Removing the item while placing must prevent deployment rather than consuming another model.

For personal beacons, test all four sides. Hidden side variants use ib_example_personal_0 through _3. A captured deployed beacon should retain its original side and custom family when picked up. Test ACE kits, belt/ground transitions and another player picking it up.

## Objects in Eden/Zeus

- **Example jammer** (`ib_example_jammer`): open/start/stop, move, load/unload, hack and destroy. It inherits the standard jammer model and behavior.
- **Example vehicle rescue beacon** (`ib_example_rescue`): activate/pack, move, return to a vehicle with an empty beacon slot, then grab it again. It must remain the Example class. Empty the vehicle's initially supplied beacon slot first.

Enable Configure Addons > Fieldlink Debug > Enable RPT Debug only if diagnostics are needed. Geometry, ACE interactions, multiplayer and JIP require actual in-game checks; a successful package build does not establish them.
