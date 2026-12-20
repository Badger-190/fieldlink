#include "\z\fieldlink\addons\main\script_function.hpp"
["fieldlink_beacon_unlimited","CHECKBOX",["Whole-map detection","Ignore distance when tracking rescue beacons."],[FIELDLINK_SETTINGS_RADIOS,"Rescue Beacons"],true,1] call CBA_fnc_addSetting;
["fieldlink_beacon_range","SLIDER",["Detection range (km)","Used when whole-map detection is disabled."],[FIELDLINK_SETTINGS_RADIOS,"Rescue Beacons"],[1,40,10,0],1] call CBA_fnc_addSetting;
["fieldlink_beacon_visibility","LIST",["Beacon visibility","Ownership is assigned from the deploying player's side."],[FIELDLINK_SETTINGS_RADIOS,"Rescue Beacons"],[[0,1,2],["Own side","Own side and allies","Everyone"],1],1] call CBA_fnc_addSetting;
