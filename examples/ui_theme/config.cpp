#include "script_component.hpp"
class CfgPatches {
 class ib_example_ui_theme {
  name = "Fieldlink Example UI Theme";
  author = "Ironburrow Studios";
  requiredVersion = 2.20;
  requiredAddons[] = {"fieldlink_main","fieldlink_tablet","fieldlink_short_range","fieldlink_long_range"};
  units[] = {}; weapons[] = {};
 };
};
class CfgFieldlinkThemes {
 class ib_example_night {
  apiVersion = 1;
  displayName = "Ironburrow Night (example)";
  ink = "#e3f3ff"; muted = "#b6cadb";
  edge = "#58778f"; accent = "#83cfff";
  surface = "#101923"; panel = "#263e55"; button = "#203145";
  browserFont = "Arial";
  nativeFont = "RobotoCondensedBold";
  radioFont = "EtelkaMonospacePro";
  radioInk = "#102000";
  // These demonstrate artwork hooks using stock assets. Replace with your PBO paths.
  tabletTexture = "\z\fieldlink\addons\tablet\ui\tablet.paa";
  srTexture = "\z\fieldlink\addons\short_range\ui\radio_152.paa";
  lrTexture = "\z\fieldlink\addons\long_range\ui\radio_lr.paa";
  programmerTexture = "\z\fieldlink\addons\radios\ui\programmer.paa";
 };
};
