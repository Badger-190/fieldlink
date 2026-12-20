#include "\z\fieldlink\addons\main\script_function.hpp"
// Scheduled server discovery: terrain towers plus editor/Zeus-created towers.
if (!isServer || {FIELDLINK_VAR(radios,towerScanRunning)}) exitWith {};
FIELDLINK_VAR(radios,towerScanRunning) = true;
private _normalise = {params ["_path"];(toLower _path splitString "\") joinString "\"};
private _models = FIELDLINK_TOWER_CLASSES apply {[getText (configFile >> "CfgVehicles" >> _x >> "model")] call _normalise};
private _found = nearestTerrainObjects [[worldSize/2,worldSize/2], ["TRANSMITTER"],worldSize * 0.72,false,true];
{
    _found append (allMissionObjects _x);
    sleep 0.01;
} forEach FIELDLINK_TOWER_CLASSES;
{
    private _tower = _x;
    private _model = [(getModelInfo _tower) param [1,""]] call _normalise;
    if (!isNull _tower && {(typeOf _tower) in FIELDLINK_TOWER_CLASSES || {_model != "" && {_model in _models}}} && {isNil {_tower getVariable FIELDLINK_QVAR(radios,towerId)}}) then {
        private _id = FIELDLINK_VAR(radios,nextTowerId) toFixed 0;
        FIELDLINK_VAR(radios,nextTowerId) = FIELDLINK_VAR(radios,nextTowerId) + 1;
        _tower setVariable [FIELDLINK_QVAR(radios,towerId),_id];
        FIELDLINK_VAR(radios,towerObjects) set [_id,_tower];
    };
} forEach _found;
FIELDLINK_VAR(radios,nextTowerScan) = diag_tickTime + FIELDLINK_TOWER_SCAN_INTERVAL;
FIELDLINK_VAR(radios,towerScanRunning) = false;
