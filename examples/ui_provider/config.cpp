#include "script_component.hpp"
class CfgPatches {
 class ib_example_ui_provider {
  name = "Fieldlink Alternate Layout Example"; author = "Ironburrow Studios";
  requiredVersion = 2.20;
  requiredAddons[] = {"fieldlink_main","fieldlink_short_range","fieldlink_long_range","fieldlink_phone","fieldlink_tablet","fieldlink_jamming","fieldlink_beacon"};
  units[] = {"ib_example_jammer","ib_example_rescue"}; weapons[] = {"ib_example_sr","ib_example_lr","ib_example_phone","ib_example_tablet","ib_example_signal","ib_example_programmer","ib_example_booster","ib_example_personal"};
 };
};
class CfgFunctions {class ib_example {class ui {class layout {file = "\ib\example_ui_provider\addons\main\fn_layout.sqf";};};};};
class CfgFieldlinkUIProviders {
 class ib_example_console {
  apiVersion = 1; displayName = "Wide console (example)";
  class SR {layoutFunction = "ib_example_fnc_layout";};
  class LR {layoutFunction = "ib_example_fnc_layout";};
  class Phone {layoutFunction = "ib_example_fnc_layout";};
  class Programmer {layoutFunction = "ib_example_fnc_layout";};
  class Tablet {layoutFunction = "ib_example_fnc_layout";};
  class SignalTool {layoutFunction = "ib_example_fnc_layout";};
  // Music deliberately retains Fieldlink layout.
 };
};

// Physical radio items choose this provider automatically, independently of the picker.
class CfgWeapons {
 #include "equipment_items.hpp"
 class fieldlink_phone; class fieldlink_tablet; class fieldlink_signal_detector; class fieldlink_radio_programmer;
 class ib_example_phone: fieldlink_phone {displayName = "Example Phone";fieldlink_uiProvider = "ib_example_console";};
 class ib_example_tablet: fieldlink_tablet {displayName = "Example Tablet";fieldlink_uiProvider = "ib_example_console";};
 class ib_example_signal: fieldlink_signal_detector {displayName = "Example Signal Tool";fieldlink_uiProvider = "ib_example_console";};
 class ib_example_programmer: fieldlink_radio_programmer {scope = 2;scopeArsenal = 2;displayName = "Example Programmer";fieldlink_uiProvider = "ib_example_console";};
 class fieldlink_radio_152;
 class fieldlink_radio_lr;
 class ib_example_sr: fieldlink_radio_152 {
  displayName = "Example Console SR";
  descriptionShort = "Example SR with 2.1 km nominal clear-terrain range.";
  fieldlink_radios_range = 2100;
  fieldlink_radios_family = "ib_example_sr";
  fieldlink_uiProvider = "ib_example_console";
  baseWeapon = "ib_example_sr";
  ace_arsenal_uniqueBase = "ib_example_sr";
 };
 class ib_example_lr: fieldlink_radio_lr {
  displayName = "Example Console LR";
  descriptionShort = "Example LR with 12 km nominal clear-terrain range.";
  fieldlink_radios_range = 12000;
  fieldlink_radios_family = "ib_example_lr";
  fieldlink_uiProvider = "ib_example_console";
  baseWeapon = "ib_example_lr";
  ace_arsenal_uniqueBase = "ib_example_lr";
 };
 #include "instances.hpp"
};
#include "equipment_objects.hpp"
