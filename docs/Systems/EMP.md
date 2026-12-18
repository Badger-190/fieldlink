# EMP

Implemented in build 0.1.0.233; device/effect corrections in 0.1.0.234. Automated checks and local packaging are separate from pending Arma, dedicated-server and JIP validation.

## Modes and protection

Configure Addons > **Fieldlink EMP** contains server-enforced mode, resistance, recovery and failure-threshold settings. Realism defaults on. Client-only settings adjust the EMP sound volume and brief flash. Existing Enable RPT Debug controls diagnostics and remains off by default.

Arcade keeps equipment in inventory and disables it temporarily, default 120 seconds. Realism defaults vehicles to repair and equipment to a 300-second outage. No inventory deletion, loadout replacement, explosion, extra voice echo, audio processing change, or saved tablet/channel data reset is performed.

Effective exposure is pulse strength multiplied by linear distance falloff and remaining susceptibility `(1 - resistance/100)`. Default failure threshold is 10. Resistance 100 is immune. Intercom is a separate fault, default threshold 30, with resistance defaulting to vehicle resistance plus 20, capped at 100. It can be targeted independently of engine/equipment failure. Occupants who are not turned out receive additional protection from their vehicle's resistance.

Category defaults: cars 10, armor 40, helicopters 20, planes 25, artillery 30, ships 15, UAV/UGV 10, static weapons 10, other land vehicles 10, other aircraft 20, electronic equipment 0. All are adjustable. Artillery/UAV classification precedes their underlying vehicle family.

Protection precedence is object override, inherited class config, then category setting. Object values of -1 inherit. Explicit zero is valid. Recovery class/object overrides apply in Realism; Arcade uses its shared timer.

```cpp
fl_emp_resistance = 40;           // 0..100, 100 immune
fl_emp_recovery_type = "timer";  // "timer" or "repair"
fl_emp_recovery_time = 180;       // seconds; timer 0 never automatically recovers
fl_emp_intercom_resistance = 60; // optional, separate vehicle intercom protection
fl_emp_electronic = 1;           // identifies additional electronic object/item classes
```

A zero timer is permanent for that mission unless explicitly recovered by mission code. Repeated pulses never shorten an existing outage; an existing permanent/repair fault cannot be changed to an expiring timer by another pulse.

## Eden, Zeus and mission activation

Eden: Modules > Fieldlink > **EMP Device / Pulse**. Set radius, power, mode (-1 uses settings), cooldown, reusable/one-shot, target categories and effects. Auto-start is off. Sync a trigger for rising-edge activation. Sync an object/vehicle to use its current position as the emitter. Nearby player activation defaults on for an ACE object interaction and scroll action on that device. Previously saved modules may retain their old disabled checkbox: enable it in their attributes. The source objects/vehicles and their occupants and attached equipment are excluded from their own pulses without changing resistance against other EMPs. Multiple synced devices emit separately; a destroyed device does not move the pulse to the module position.

Sync to a Fieldlink hack target, or its hacking objective module, to activate on a successful hack. Mission scripts can use:

```sqf
// Server execution, for example inside a trigger's server-only activation.
[myEmpModule] call fieldlink_fnc_emp_activate;
// Direct server API: ASL position, radius, power, mode, vehicle/equipment/intercom, effects.
[getPosASL myDevice,500,100,1,[true,true,true],true] spawn fieldlink_fnc_emp_pulse;
```

Zeus: **Fire EMP Pulse**, **Set Up EMP Device**, and **Configure EMP Protection**. Place the latter two on a target. The native panel configures the same parameters. Protection can also be set in an Eden object's **Fieldlink EMP** attributes. Changing protection affects future pulses, not faults already applied.

Only Zeus may submit runtime pulse/protection configuration; ordinary players can activate an explicitly enabled nearby device. The server validates ownership, proximity, consciousness, one-shot consumption and cooldown. Module replay does not reset recovery timers.

## Custom devices and scripts

The requested `lf_` device fields are distinct from the existing `fl_` resistance/recovery fields. Define them in a placeable CfgVehicles class; child classes inherit them. No module is required.

```cpp
class MyEMPDevice: MyExistingDeviceBase {
    lf_isEMP = 1;          // 1 enables automatic registration; 0 opts out
    lf_emp_range = 750;    // metres, clamped to 1..10000
    lf_emp_strength = 90;  // clamped to 1..100
};
```

Config devices are registered on mission initialization and creation. They offer the same ACE and scroll actions and are one-shot by default. A synced/Zeus module, if assigned, controls the device instead. To configure a normal object through mission code, run on the server:

```sqf
myDevice setVariable ["lf_isEMP",1,true];
myDevice setVariable ["lf_emp_range",750,true];
myDevice setVariable ["lf_emp_strength",90,true];
[myDevice] call fieldlink_fnc_emp_register;
// Optional reusable device controls, set before firing:
myDevice setVariable ["Reusable",true,true];
myDevice setVariable ["Cooldown",60,true];
```

Fire a configured device or Eden/Zeus module from a trigger, hacking script or other server script:

```sqf
if (isServer) then {
    [myDevice] call fieldlink_fnc_emp_activate;
    // Or: [myEmpModule] call fieldlink_fnc_emp_activate;
};
```

Activation respects one-shot/cooldown rules. It returns false if unavailable. It is server-only, not an unrestricted client remote-execution endpoint. Trusted mission code can also call the direct pulse API above; its optional seventh parameter is an array of source objects to protect:

```sqf
if (isServer) then {
    [getPosASL myDevice,750,90,-1,[true,true,true],true,[myDevice]] spawn fieldlink_fnc_emp_pulse;
};
```

EMP effects now use the actual viewing position, including Zeus camera. The blast gain is four times the earlier gain, still scaled by the client's EMP volume and positional attenuation. A separate title layer prevents the notification from overwriting the flash. Local blue light, a fading expanding sphere and refraction particles provide a visible source pulse, with automatic cleanup and no damage. Module/client effects switches remain honored. Creating a Zeus device configures it; it does not fire until its interaction or script is used.

## Equipment effects and recovery

- Carried, mounted and placed Fieldlink radios stop receiving/transmitting. Handset paths follow the physical radio. Tuning, channels and volume settings remain. Offline prototype radios cannot obtain a fresh identity to escape a fault.
- Intercom and the vehicle's infantry phone lose that vehicle's intercom path independently of normal proximity speech.
- Fieldlink tablets, phones, signal tools and carried programmers become unavailable. Existing supported tablet/phone/radio screens close. Tablet files, operation plans, contacts and settings remain intact.
- Speakers/vehicle music stop streaming during an outage using the existing stream-enable path. Jammers, boosters, towers and rescue beacons stop providing their function. Playback intent and tuning are retained for recovery.
- Vehicle engines/lights are held off; NV/TI equipment and vehicle sensors are disabled. Sensor enable states are restored per machine. UAV terminal connections are disconnected for an affected terminal or UAV. NVGs, GPS, weapon lights/lasers and electronic optics have local availability enforcement.
- Realism engine, avionics and battery hitpoints are raised to at least 0.95 without scripted destruction effects. Existing greater damage is preserved. Repair those hitpoints with ACE's normal repair workflow, or Arma repair without ACE. Recovery waits for owner acknowledgement and repaired hitpoints below 0.94. It never sets overall damage to zero or heals unrelated battle damage.
- Equipment and vehicles without suitable hitpoints offer **Repair EMP electronics (10 seconds)** when configured for repair. With ACE Repair loaded this requires an ACE engineer plus toolkit. Without ACE it requires the engineer trait or toolkit. Moving away, death or unconsciousness cancels the repair.

Faults follow numbered radio identity, backpacks, normal Take/Put inventory transfers, speaker/beacon conversions and packed boosters. Unnumbered identical inventory copies have no independent engine identity, so remaining copies conservatively share their class fault. Scripted inventory replacement outside those events must use the conversion API; it is not a supported way to restore an EMP-damaged item. Faults are mission state, not portable save-file damage.

## Compatibility boundary

Arma has no universal switch for every mod's electronics. Fieldlink equipment is integrated directly. Third-party scripted electronics and engine-only features without a disable API, such as mine-detector processing, require a compatibility adapter. An outage record alone does not disable an arbitrary third-party script, mechanical weapon, or custom MFD. This implementation does not claim universal compatibility with every mod's electronics.

Adapters can query `[_object,_itemClass] call fieldlink_fnc_main_empDisabled`, or `[_vehicle] call fieldlink_fnc_main_empDisabled` for whole-vehicle faults. Intercom uses `[_vehicle,"intercom",false]`. The main query returns false without active faults, including when the EMP addon is absent.

CBA global events: `fieldlink_emp_disabled` receives `[object,key,[key,deadline,recoveryType,strength]]`; `fieldlink_emp_recovered` receives `[object,key]`. Keys are item classes, `*` for an entire object, or `intercom`. Deadline -1 means permanent timer, -2 repair, otherwise serverTime deadline. For conversions call the server-only `[_source,_sourceKey,_destination,_destinationKey] call fieldlink_fnc_emp_convert`. Explicit mission recovery: `[_object,_key] call fieldlink_fnc_emp_recover` on the server.

## Ownership, performance and provenance

The new `addons/emp/` owns all EMP implementation, state, recovery, module UI and effects. Other addons only query availability or forward conversions. No native audio source or binary change is required. The server performs a scheduled search once per pulse, yielding between targets, not an every-frame world scan. Recovery processes only the affected registry. A 10 km configurable pulse can still have a significant one-time discovery cost and needs mission-specific profiling.

State is public for late joiners. Local enforcement follows vehicle locality changes; sensor snapshots are local because Arma sensor enable commands have local effects. Sound playback is explicitly local after server dispatch, preventing each client from rebroadcasting it.

Read-only reference: extracted CEW EMP config version 2.8, no upstream revision available. Original implementation, no CEW source copied. Four CC0 sound conversions are credited in [EMP credits](../../addons/emp/CREDITS.md). Reference folders are unchanged.

API references: [setHitIndex](https://community.bistudio.com/wiki/setHitIndex), [equipmentDisabled](https://community.bistudio.com/wiki/equipmentDisabled), [vehicle sensors](https://community.bistudio.com/wiki/enableVehicleSensor), [playSound3D](https://community.bistudio.com/wiki/playSound3D), [ACE repair framework](https://ace3.acemod.org/wiki/framework/repair-framework).

## Validation

76 production SQF policy/state checks cover inheritance, override zeros, immunity, Arcade/Realism, target selection, intercom isolation, timer expiry, repair acknowledgement, authority, cooldown, one-shot/reusable devices, transfers and conversions. Engine/config inheritance and networking are explicitly shimmed. Existing world-radio, intercom and channel suites add 100 checks. The existing full native audio regression executable passed; the DLL remains byte-identical to build 232. This is not in-game proof.

Friday runtime acceptance is recorded in the [three-player checklist](../Technical/Three-Player-Test-Checklist.md). Verify matching builds on all machines, editor panels, hacking/trigger activation, ACE and vanilla repair separately, inventory retention, physical speakers/handsets, JIP/locality, frame times and unaffected audio before release.
