#include "script_component.hpp"
class CfgPatches {class ib_halo_main {
 name = "Fieldlink Halo Equipment Example";author = "Ironburrow Studios";requiredVersion = 2.20;
 requiredAddons[] = {"fieldlink_main","fieldlink_short_range","fieldlink_long_range","fieldlink_tablet","fieldlink_jamming","cba_common"};
 units[] = {};weapons[] = {"ib_halo_odst_sr","ib_halo_odst_lr","ib_halo_spartan_sr","ib_halo_spartan_lr","ib_halo_marine_sr","ib_halo_marine_lr","ib_halo_tablet","ib_halo_programmer","ib_halo_signal"};
 versionAr[] = {MAJOR,MINOR,PATCH,BUILD};
};};
class CfgFunctions {class ib_halo {class main {
 class layout {file = "\z\ib_halo\addons\main\fn_layout.sqf";};
 class render {file = "\z\ib_halo\addons\main\fn_render.sqf";};
 class cleanup {file = "\z\ib_halo\addons\main\fn_cleanup.sqf";};
};};};
class CfgFieldlinkUIProviders {
 class ib_halo_odst {apiVersion=1;displayName="UNSC / ODST";
  class SR {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class LR {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class Programmer {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class Tablet {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";document="\z\ib_halo\addons\main\ui\tablet.html";};
  class SignalTool {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
 };
 class ib_halo_spartan {apiVersion=1;displayName="UNSC / SPARTAN";
  class SR {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class LR {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class Programmer {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class Tablet {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";document="\z\ib_halo\addons\main\ui\tablet.html";};
  class SignalTool {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
 };
 class ib_halo_marine {apiVersion=1;displayName="UNSC / MARINE";
  class SR {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class LR {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class Programmer {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class Tablet {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";document="\z\ib_halo\addons\main\ui\tablet.html";};
  class SignalTool {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
 };
 class ib_halo_equipment {apiVersion=1;displayName="UNSC / EQUIPMENT";
  class SR {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class LR {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class Programmer {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
  class Tablet {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";document="\z\ib_halo\addons\main\ui\tablet.html";};
  class SignalTool {layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";};
 };
};
class CfgWeapons {
 class fieldlink_radio_152;class fieldlink_radio_lr;class fieldlink_tablet;class fieldlink_radio_programmer;class fieldlink_signal_detector;
 class ib_halo_odst_sr: fieldlink_radio_152 {
 displayName="ODST Wrist Radio (SR)";descriptionShort="ODST Wrist Radio (SR). Original Halo-inspired interface, Fieldlink audio and existing world model.";
 fieldlink_radios_family="ib_halo_odst_sr";fieldlink_uiProvider="ib_halo_odst";ib_halo_style="odst";
 baseWeapon="ib_halo_odst_sr";ace_arsenal_uniqueBase="ib_halo_odst_sr";picture="\z\ib_halo\addons\main\ui\odst_icon.paa";
 };
 class ib_halo_odst_lr: fieldlink_radio_lr {
 displayName="ODST Wrist Radio (LR)";descriptionShort="ODST Wrist Radio (LR). Original Halo-inspired interface, Fieldlink audio and existing world model.";
 fieldlink_radios_family="ib_halo_odst_lr";fieldlink_uiProvider="ib_halo_odst";ib_halo_style="odst";
 baseWeapon="ib_halo_odst_lr";ace_arsenal_uniqueBase="ib_halo_odst_lr";picture="\z\ib_halo\addons\main\ui\odst_icon.paa";
 };
 class ib_halo_spartan_sr: fieldlink_radio_152 {
 displayName="SPARTAN Helmet Radio (SR)";descriptionShort="SPARTAN Helmet Radio (SR). Original Halo-inspired interface, Fieldlink audio and existing world model.";
 fieldlink_radios_family="ib_halo_spartan_sr";fieldlink_uiProvider="ib_halo_spartan";ib_halo_style="spartan";
 baseWeapon="ib_halo_spartan_sr";ace_arsenal_uniqueBase="ib_halo_spartan_sr";picture="\z\ib_halo\addons\main\ui\spartan_icon.paa";
 };
 class ib_halo_spartan_lr: fieldlink_radio_lr {
 displayName="SPARTAN Helmet Radio (LR)";descriptionShort="SPARTAN Helmet Radio (LR). Original Halo-inspired interface, Fieldlink audio and existing world model.";
 fieldlink_radios_family="ib_halo_spartan_lr";fieldlink_uiProvider="ib_halo_spartan";ib_halo_style="spartan";
 baseWeapon="ib_halo_spartan_lr";ace_arsenal_uniqueBase="ib_halo_spartan_lr";picture="\z\ib_halo\addons\main\ui\spartan_icon.paa";
 };
 class ib_halo_marine_sr: fieldlink_radio_152 {
 displayName="MARINE Handheld Radio (SR)";descriptionShort="MARINE Handheld Radio (SR). Original Halo-inspired interface, Fieldlink audio and existing world model.";
 fieldlink_radios_family="ib_halo_marine_sr";fieldlink_uiProvider="ib_halo_marine";ib_halo_style="marine";
 baseWeapon="ib_halo_marine_sr";ace_arsenal_uniqueBase="ib_halo_marine_sr";picture="\z\ib_halo\addons\main\ui\marine_icon.paa";
 };
 class ib_halo_marine_lr: fieldlink_radio_lr {
 displayName="MARINE Handheld Radio (LR)";descriptionShort="MARINE Handheld Radio (LR). Original Halo-inspired interface, Fieldlink audio and existing world model.";
 fieldlink_radios_family="ib_halo_marine_lr";fieldlink_uiProvider="ib_halo_marine";ib_halo_style="marine";
 baseWeapon="ib_halo_marine_lr";ace_arsenal_uniqueBase="ib_halo_marine_lr";picture="\z\ib_halo\addons\main\ui\marine_icon.paa";
 };
 class ib_halo_tablet: fieldlink_tablet {scope=2;scopeArsenal=2;displayName="UNSC TACPAD";fieldlink_uiProvider="ib_halo_equipment";picture="\z\ib_halo\addons\main\ui\tablet_icon.paa";};
 class ib_halo_programmer: fieldlink_radio_programmer {scope=2;scopeArsenal=2;displayName="UNSC COMSEC Programmer";fieldlink_uiProvider="ib_halo_equipment";picture="\z\ib_halo\addons\main\ui\programmer_icon.paa";};
 class ib_halo_signal: fieldlink_signal_detector {scope=2;scopeArsenal=2;displayName="UNSC Signal Recon Tool";fieldlink_uiProvider="ib_halo_equipment";picture="\z\ib_halo\addons\main\ui\signal_icon.paa";};
 #include "instances.hpp"
};
