#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_branch"];
switch (_branch) do {
 case "Infantry": {["Battlefield Commander","Platoon Leader","Squad Leader","Infantryman"]};
 case "Armor": {["Battlefield Commander","Platoon Leader","Vehicle Commander","Crewman"]};
 case "Air": {["Battlefield Commander","Squadron Commander","Flight Commander","Pilot"]};
 default {[]};
}
