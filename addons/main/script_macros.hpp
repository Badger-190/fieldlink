#ifndef FIELDLINK_SCRIPT_MACROS_HPP
#define FIELDLINK_SCRIPT_MACROS_HPP

// Single version source for HEMTT and addon configs.
#define MAJOR 0
#define MINOR 1
#define PATCH 0
#define BUILD 254
#define FIELDLINK_VERSION_ARRAY MAJOR,MINOR,PATCH,BUILD

// All runtime function entries share the same local incompatibility gate.
#define FIELDLINK_RUNTIME_GUARD if (uiNamespace getVariable ["fieldlink_main_incompatible",false]) exitWith {false}

// Expansion helpers. The outer layer expands arguments before stringification.
#define FIELDLINK_STRINGIFY_RAW(value) #value
#define FIELDLINK_STRINGIFY(value) FIELDLINK_STRINGIFY_RAW(value)
#define FIELDLINK_VERSION_TEXT_RAW(major,minor,patch,build) major.minor.patch.build
#define FIELDLINK_VERSION_TEXT FIELDLINK_STRINGIFY(FIELDLINK_VERSION_TEXT_RAW(MAJOR,MINOR,PATCH,BUILD))

// Configure Addons top-level categories. Keybind categories remain independent.
#define FIELDLINK_SETTINGS_CLIENT_SERVER "Fieldlink Client and Server"
#define FIELDLINK_SETTINGS_TABLET "Fieldlink Tablet"
#define FIELDLINK_SETTINGS_RADIOS "Fieldlink Radios"
#define FIELDLINK_SETTINGS_HACKING "Fieldlink Hacking"
#define FIELDLINK_SETTINGS_DEBUG "Fieldlink Debug"

// Personal rescue beacon ground interaction reach, in meters.
#define FIELDLINK_PERSONAL_INTERACTION_RANGE 5

// Shared identity and config metadata.
#define FIELDLINK_NAME "Fieldlink"
#define FIELDLINK_JAMMING_CATEGORY ["Fieldlink","Jamming"]
#define FIELDLINK_AUTHOR "Fieldlink"
#define FIELDLINK_REQUIRED_VERSION 2.22
#define FIELDLINK_ADDON(component) fieldlink_##component
#define FIELDLINK_MAIN_ADDON FIELDLINK_ADDON(main)
#define FIELDLINK_CATEGORY fieldlink
#define FIELDLINK_ADDON_NAME(component) FIELDLINK_STRINGIFY(Fieldlink - component)

// Explicit component arguments keep definitions out of component headers.
#define FIELDLINK_FUNC(component,name) fieldlink_fnc_##component##_##name
#define FIELDLINK_QFUNC(component,name) FIELDLINK_STRINGIFY(FIELDLINK_FUNC(component,name))
#define FIELDLINK_VAR(component,name) fieldlink_##component##_##name
#define FIELDLINK_QVAR(component,name) FIELDLINK_STRINGIFY(FIELDLINK_VAR(component,name))
#define FIELDLINK_PATH(component,file) \z\fieldlink\addons\component\file
#define FIELDLINK_QPATH(component,file) FIELDLINK_STRINGIFY(FIELDLINK_PATH(component,file))

// Local voice defaults and CBA controls.
#define FIELDLINK_VOICE_RANGES [5,20,60,90]
#define FIELDLINK_VOICE_LABELS ["Whispering","Normal","Yelling","Shouting"]
#define FIELDLINK_VOICE_DEFAULT_LEVEL 1
#define FIELDLINK_VOICE_COLORS [[0.2,0.85,0.25,1],[1,0.85,0.1,1],[1,0.45,0.05,1],[0.95,0.1,0.1,1]]
#define FIELDLINK_VOICE_HUD_LABEL 4100
#define FIELDLINK_VOICE_HUD_SEGMENT 4110
#define FIELDLINK_VOICE_INVESTIGATE_TIME 20
#define FIELDLINK_VOICE_INVESTIGATE_COOLDOWN 25
#define FIELDLINK_VOICE_OCCLUSION_INTERVAL 0.25
#define FIELDLINK_VOICE_BARRIER_RANGE 0.3
#define FIELDLINK_VOICE_MIN_RANGE_SCALE 0.08
#define FIELDLINK_VOICE_OUTDOOR_OBSTRUCTION 0.35
#define FIELDLINK_VOICE_OUTDOOR_GAIN 0.55
#define FIELDLINK_VOICE_TRANSMISSION_GAIN 0.35
#define FIELDLINK_VOICE_AI_AUDIBILITY 0.02
#define FIELDLINK_VOICE_PORT 9988
#define FIELDLINK_VOICE_CATEGORY ["Fieldlink","Client Settings"]
#define FIELDLINK_SETTING_CLIENT_ONLY 2
#define FIELDLINK_ACE_ARSENAL_IDD 1127001
#define FIELDLINK_KEY_MOUSE_BASE 0xF0
#define FIELDLINK_KEY_WHEEL_UP 0xF8
#define FIELDLINK_KEY_WHEEL_DOWN 0xF9
#define FIELDLINK_KEY_M 0x32
#define FIELDLINK_KEY_F9 0x43
#define FIELDLINK_KEY_F10 0x44
#define FIELDLINK_DEBUG_DURATION 65
#define FIELDLINK_DEBUG_CAPTURE_DURATION 5
#define FIELDLINK_EXTENSION "fieldlink"
#define FIELDLINK_RADIO_BASE "fieldlink_radio_152"
#define FIELDLINK_RADIO_ITEM_MODEL "\A3\Weapons_F\Ammo\mag_radio.p3d"
#define FIELDLINK_LR_BASE "fieldlink_radio_lr"
#define FIELDLINK_RADIO_BASES [FIELDLINK_RADIO_BASE,FIELDLINK_LR_BASE]
#define FIELDLINK_LR_RANGE 20000
#define FIELDLINK_RADIO_MAX_NOMINAL_RANGE 50000
#define FIELDLINK_LR_INSTANCE(number) class fieldlink_radio_lr_##number: fieldlink_radio_lr {scope = 1; scopeArsenal = 0; baseWeapon = FIELDLINK_LR_BASE; displayName = FIELDLINK_STRINGIFY(Fieldlink Long Range - number);};
#define FIELDLINK_RADIO_POOL 256
#define FIELDLINK_RADIO_MIN_CHANNEL 300
#define FIELDLINK_RADIO_MAX_CHANNEL 5120
#define FIELDLINK_LR_MAX_CHANNEL 999
#define FIELDLINK_SR_MIN_CHANNEL 1000
#define FIELDLINK_LR_DEFAULTS [300,301,false,"0000",false,"0000",7,0,0,false]
#define FIELDLINK_RADIO_DEFAULTS [1110,1111,false,"0000",false,"0000",7,0,0,false]
#define FIELDLINK_RADIO_CATEGORY ["Fieldlink","Radios"]
#define FIELDLINK_KEY_CAPS 0x3A
#define FIELDLINK_KEY_P 0x19
#define FIELDLINK_KEY_T 0x14
#define FIELDLINK_KEY_DIGITS [0x02,0x03,0x04,0x05,0x06,0x07,0x08,0x09,0x0A,0x0B]
#define FIELDLINK_KEY_NUMPAD1 0x4F
#define FIELDLINK_KEY_NUMPAD2 0x50
#define FIELDLINK_KEY_NUMPAD3 0x51
#define FIELDLINK_KEY_NUMPAD4 0x4B
#define FIELDLINK_RADIO_IDD 15213
#define FIELDLINK_RADIO_SCREEN 15214
#define FIELDLINK_RADIO_EDIT 15215
#define FIELDLINK_RADIO_LABEL 15216
#define FIELDLINK_RADIO_EAR 15217
#define FIELDLINK_RADIO_SPEAKER 15218
#define FIELDLINK_RADIO_SPEAKER_RANGE 10
#define FIELDLINK_RADIO_INSTANCE(number) class fieldlink_radio_152_##number: fieldlink_radio_152 {scope = 1; scopeArsenal = 0; baseWeapon = FIELDLINK_RADIO_BASE; displayName = FIELDLINK_STRINGIFY(Fieldlink 152 - number);};
#define FIELDLINK_REGISTER_FUNCTION(component,name) class component##_##name {file = FIELDLINK_QPATH(component,functions\fnc_##name.sqf);}

// Phone identity, controls and local Snake board.
#define FIELDLINK_PHONE_ITEM "fieldlink_phone"
#define FIELDLINK_PHONE_RING_SOUND(CLASS,FILE,GAIN) class CLASS {name = ""; sound[] = {FIELDLINK_QPATH(phone,FILE),GAIN,1}; titles[] = {};}
#define FIELDLINK_PHONE_CATEGORY ["Fieldlink","Phone"]
#define FIELDLINK_PHONE_IDD 15300
#define FIELDLINK_TABLET_IDD 17800
#define FIELDLINK_EMP_IDD 17930
#define FIELDLINK_PHONE_SCREEN 15301
#define FIELDLINK_PHONE_DIAL_DURATION 9.392154
#define FIELDLINK_PHONE_RINGBACK_DURATION 1.182018
#define FIELDLINK_PHONE_RINGBACK_GAP 1
#define FIELDLINK_PHONE_ANSWER_END 14.938208
#define FIELDLINK_PHONE_UNREACHABLE_DURATION 3.850159
#define FIELDLINK_PHONE_OPEN 15303
#define FIELDLINK_PHONE_CALL 15304
#define FIELDLINK_PHONE_END 15305
#define FIELDLINK_PHONE_COLUMNS 16
#define FIELDLINK_PHONE_ROWS 14
#define FIELDLINK_PHONE_RESERVED_UID "76561198145288905"
#define FIELDLINK_PHONE_RESERVED_NUMBER "00190"
#define FIELDLINK_KEY_UP 0xC8
#define FIELDLINK_KEY_DOWN 0xD0
#define FIELDLINK_KEY_LEFT 0xCB
#define FIELDLINK_KEY_RIGHT 0xCD
#define FIELDLINK_KEY_SPACE 0x39

// Vehicle acoustic classes and close-seat conversation distances (metres).
#define FIELDLINK_CABIN_OPEN 0
#define FIELDLINK_CABIN_CAR 1
#define FIELDLINK_CABIN_ARMOR 2
#define FIELDLINK_CABIN_AIR 3
#define FIELDLINK_CABIN_CLEAR_DISTANCE 1.5
#define FIELDLINK_CABIN_MUFFLED_DISTANCE 3


#define FIELDLINK_VEHICLE_RADIO_PREFIX "vehicle:"

#define FIELDLINK_VEHICLE_PEER_BASE 1000000

#define FIELDLINK_CABIN_OPEN_AIR 4

// Vanilla repeater eligibility. Small transmitter poles are intentionally excluded.
#define FIELDLINK_TOWER_CLASSES ["Land_Communication_F","Land_TTowerBig_1_F","Land_TTowerBig_2_F"]
#define FIELDLINK_BOOSTER_ITEM "fieldlink_booster_antenna"
#define FIELDLINK_BOOSTER_OBJECT "OmniDirectionalAntenna_01_black_F"
#define FIELDLINK_BOOSTER_RADIUS 50
#define FIELDLINK_BOOSTER_MULTIPLIER 2
#define FIELDLINK_TOWER_ID_BASE 10000000
#define FIELDLINK_TOWER_SCAN_INTERVAL 30
#define FIELDLINK_TOWER_RANGE 2000
#endif

// Booster placement controls (rebindable through CBA).
#define FIELDLINK_KEY_ENTER 0x1C
#define FIELDLINK_KEY_BACKSPACE 0x0E

// Exterior infantry handset reach and connected cable length (meters).
#define FIELDLINK_INFANTRY_PHONE_REACH 3
#define FIELDLINK_INFANTRY_PHONE_RANGE 10

#define FIELDLINK_KEY_LSHIFT 0x2A
#define FIELDLINK_KEY_RSHIFT 0x36
#define FIELDLINK_KEY_RCTRL 0x9D
#define FIELDLINK_KEY_RALT 0xB8
#define FIELDLINK_KEY_LCTRL 0x1D
#define FIELDLINK_KEY_LALT 0x38
